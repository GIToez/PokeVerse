#!/usr/bin/env bash
# Deployment rehearsal on a disposable Ubuntu 24.04 machine (the GitHub Actions runner).
# Runs the real bootstrap-ovh.sh and deploy.sh against this machine over SSH, then checks
# everything the live server relies on: first installation, login/movement/persistence,
# GM restart with warnings, crash recovery, the daily restart, an update with player
# warnings, automatic rollback of a broken release, backup and restore, and the Discord bot
# deployment path. Never run it on the real server.
#
#   scripts/live/rehearsal.sh <server package tar.gz> [<bot package tar.gz> <bot release id>]
set -euo pipefail

server_pkg=$(realpath "$1")
bot_pkg=${2:+$(realpath "$2")}
bot_release=${3:-}
root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d)
smtp_pid=""
trap '[ -z "$smtp_pid" ] || kill "$smtp_pid" 2>/dev/null || true' EXIT
ctl() { sudo -u pokeverse /opt/pokeverse/current/tools/pokeverse-ctl "$@"; }
journal() { sudo journalctl -u pokeverse-server.service --no-pager "$@"; }
payments_journal() { sudo journalctl -u pokeverse-payments.service --no-pager "$@"; }
step() { echo; echo "::group::REHEARSAL: $*"; }
endstep() { echo "::endgroup::"; }
fail() {
  echo "::error::REHEARSAL FAILED: $*"
  journal -n 200 || true
  payments_journal -n 40 || true
  echo "--- $(date) ($(TZ=${PV_TIMEZONE:-UTC} date +%H:%M:%S) ${PV_TIMEZONE:-UTC}), NRestarts $(restarts)"
  sudo sed -n '/BEGIN DEPLOYMENT SETTINGS/,/END DEPLOYMENT SETTINGS/{s/^smtpPassword = .*/smtpPassword = (hidden)/;p}' /opt/pokeverse/shared/config.local.lua || true
  sudo cat /opt/pokeverse/shared/server.env 2>/dev/null || true
  # ServerRestart's keys in GLOBAL_STORAGES (as of the last save)
  sudo mariadb pokeverse -e "SELECT * FROM global_storage WHERE \`key\` BETWEEN 7100 AND 7105" || true
  exit 1
}
pt() { python3 -u "$root/scripts/protocol-test.py" "$@"; }
restarts() { systemctl show -p NRestarts --value pokeverse-server.service; }
wait_restarted() {
  local before=$1
  for _ in $(seq 420); do
    [ "$(restarts)" -gt "$before" ] && systemctl is-active --quiet pokeverse-server.service && return 0
    sleep 1
  done
  fail "systemd did not start the game server again"
}

[ "${CI:-}" = true ] || { echo "This script reconfigures the machine; it only runs in CI." >&2; exit 1; }
[ "$(hostname)" != "vps-2582abd3" ] || { echo "Refusing to run on the live server." >&2; exit 1; }

step "SSH server and deploy key"
# Like OVH's Ubuntu image: the host name resolves to 127.0.1.1.
grep -q "^127\.0\.1\.1[[:space:]].*\b$(hostname)\b" /etc/hosts \
  || echo "127.0.1.1 $(hostname)" | sudo tee -a /etc/hosts >/dev/null
getent hosts "$(hostname)"
sudo apt-get install -y -q --no-install-recommends openssh-server >/dev/null
sudo systemctl start ssh
ssh-keygen -q -t ed25519 -N "" -C rehearsal -f "$work/key"
endstep

step "bootstrap-ovh.sh (twice: it must be safe to run again)"
# Caddy serves localhost with its own certificate here: no Let's Encrypt requests from CI.
sudo PAYMENTS_HOST=localhost bash "$root/scripts/live/bootstrap-ovh.sh" "$(cat "$work/key.pub")"
sudo PAYMENTS_HOST=localhost bash "$root/scripts/live/bootstrap-ovh.sh" "$(cat "$work/key.pub")" > "$work/bootstrap2.log"
grep -q "Keeping the existing database password" "$work/bootstrap2.log" || fail "second bootstrap run replaced the secrets"
[ "$(sudo grep -c 'restrict ssh-ed25519' /opt/pokeverse/.ssh/authorized_keys)" = 1 ] || fail "deploy key added twice"
endstep

export PV_HOST=127.0.0.1
PV_SSH_KEY=$(cat "$work/key")
PV_SSH_HOST_KEY=$(cut -d' ' -f1,2 /etc/ssh/ssh_host_ed25519_key.pub)
export PV_SSH_KEY PV_SSH_HOST_KEY
export PV_SERVER_PACKAGE=$server_pkg
export PV_TIMEZONE=America/Los_Angeles
export PV_WARNING_MINUTES=0
# A throwaway login key; the test logins below encrypt with it like an updated client.
openssl genrsa -out "$work/rsa.pem" 1024 2>/dev/null
PV_RSA_PRIVATE_KEY=$(cat "$work/rsa.pem")
PV_RSA_PUBLIC=$(python3 "$root/scripts/live/rsa-key.py" modulus < "$work/rsa.pem")
export PV_RSA_PRIVATE_KEY PV_RSA_PUBLIC PV_RSA_MODULUS=$PV_RSA_PUBLIC
deploy() { "$root/scripts/live/deploy.sh" "$@"; }

# Account emails go to a local SMTP server with STARTTLS and a password, like Gmail.
mail=/tmp/pokeverse-rehearsal-mail
rm -rf "$mail" && mkdir -p "$mail/box" && chmod 755 "$mail"
openssl req -x509 -newkey rsa:2048 -nodes -days 2 -subj /CN=localhost -addext subjectAltName=DNS:localhost \
  -keyout "$mail/key.pem" -out "$mail/cert.pem" 2>/dev/null
# The service has its own /tmp (PrivateTmp), so its CA file lives under /opt/pokeverse.
sudo install -m 644 "$mail/cert.pem" /opt/pokeverse/rehearsal-smtp-ca.pem
python3 -u "$root/scripts/testing/fake-smtp.py" --port 2526 --mailbox "$mail/box" --cert "$mail/cert.pem" --key "$mail/key.pem" \
  --user rehearsal@pokeverse.test --password rehearsal-app-pass > "$work/smtp.log" 2>&1 &
smtp_pid=$!
export PV_MAIL_USER=rehearsal@pokeverse.test PV_MAIL_PASSWORD=rehearsal-app-pass
export PV_SMTP_HOST=localhost PV_SMTP_PORT=2526 PV_SMTP_CA_FILE=/opt/pokeverse/rehearsal-smtp-ca.pem
# Placeholder PayPal keys: PayPal refuses them, and the service must still run and keep the game server out of it.
export PV_PAYPAL_CLIENT_ID=rehearsal-paypal-client-id-0000 PV_PAYPAL_CLIENT_SECRET=rehearsal-paypal-secret-00000000
export PV_PAYMENTS_HOST=localhost PV_PAYMENTS_CHECK=false

step "Wrong host key is refused"
if PV_SSH_HOST_KEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBadBadBadBadBadBadBadBadBadBadBadBadBadBadBad" deploy status; then
  fail "SSH accepted a wrong host key"
fi
endstep

step "verify on a fresh server"
if PV_RSA_PRIVATE_KEY=$(openssl genrsa 1024 2>/dev/null) deploy verify; then fail "verify accepted a login key the clients do not have"; fi
if PV_RSA_PRIVATE_KEY="" deploy verify; then fail "verify passed without a login key"; fi
deploy verify
endstep

step "first deployment"
deploy deploy
first=$(basename "$(readlink /opt/pokeverse/current)")
sudo -u pokeverse test -f /opt/pokeverse/backups/"$(sudo ls -1t /opt/pokeverse/backups | head -1)" || fail "no pre-deployment backup"
grep -q '^ip = "127.0.0.1"' <(sudo cat /opt/pokeverse/shared/config.local.lua) || fail "deployment settings not written"
journal | grep -q "Discord bridge listening on 127.0.0.1:7199" || fail "the Discord bridge is not listening"
for table in player_daily_tasks player_task_boards player_item_discoveries player_dex_kills; do
  [ "$(sudo mariadb -N pokeverse -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'pokeverse' AND table_name = '$table'")" = 1 ] \
    || fail "the schema update did not create $table"
done
endstep

step "payment service behind Caddy (HTTPS)"
[ "$(sudo stat -c %a /opt/pokeverse/shared/payments.env)" = 600 ] || fail "the PayPal settings are not private"
sudo grep -q '^paymentsUrl = "https://localhost"$' /opt/pokeverse/shared/config.local.lua || fail "paymentsUrl was not written"
systemctl is-active --quiet caddy || fail "Caddy is not running"
health=""
for _ in $(seq 30); do
  health=$(curl -sk --max-time 5 https://localhost/healthz || true)
  [ "$health" = ok ] && break
  sleep 1
done
[ "$health" = ok ] || fail "the payment service does not answer through Caddy"
code=$(curl -sk -o /dev/null -w '%{http_code}' "https://localhost/buy?t=00000000000000000000000000000000")
[ "$code" = 410 ] || fail "an unknown buy link answered $code instead of 410"
payments_journal | grep -q "Payments listening on 127.0.0.1:7200" || fail "the payment service is not listening"
! payments_journal | grep -q "$PV_PAYPAL_CLIENT_SECRET" || fail "the PayPal secret reached the log"
! ss -ltn | grep -q '0.0.0.0:7200\|\*:7200\|\[::\]:7200' || fail "the payment service listens beyond this machine"
ctl status | grep "Payments:"
endstep

step "players: login, movement, persistence"
sudo mariadb pokeverse -e "CALL pokeverse_create_account('rehearsal', 'rehearsal1'); CALL pokeverse_create_character('rehearsal', 'Rehearsal Trainer', 1);
  CALL pokeverse_create_account('rehearsalgm', 'rehearsal1'); CALL pokeverse_create_character('rehearsalgm', 'Rehearsal Admin', 0);" >/dev/null
PV_CHARACTER="Rehearsal Admin" PV_GROUP=6 deploy set-group
sudo mariadb pokeverse -e "CALL pokeverse_create_account('rehearsalreuse', 'rehearsal1');
  CALL pokeverse_create_character('rehearsalreuse', 'Rehearsal Reuse', 0);
  UPDATE players SET deleted = 1 WHERE name = 'Rehearsal Reuse';
  CALL pokeverse_create_character('rehearsalreuse', 'Rehearsal Reuse', 1);" >/dev/null
PV_CHARACTER="Rehearsal Reuse" PV_GROUP=2 deploy set-group
[ "$(sudo mariadb -N pokeverse -e "SELECT group_id FROM players WHERE name = 'Rehearsal Reuse' AND deleted = 0")" = 2 ] \
  || fail "set-group did not change the recreated character"
if PV_CHARACTER="Rehearsal Nobody" PV_GROUP=2 deploy set-group; then fail "set-group accepted a missing character"; fi
premdays() { sudo mariadb -N pokeverse -e "SELECT a.premdays FROM accounts a JOIN players p ON p.account_id = a.id WHERE p.name = 'Rehearsal Reuse' AND p.deleted = 0"; }
PV_CHARACTER="Rehearsal Reuse" PV_PREMIUM_DAYS=30 deploy set-premium
[ "$(premdays)" = 30 ] || fail "set-premium did not set 30 days"
PV_CHARACTER="Rehearsal Reuse" PV_PREMIUM_DAYS=unlimited deploy set-premium
[ "$(premdays)" = 65535 ] || fail "set-premium did not set unlimited premium"
if PV_CHARACTER="Rehearsal Reuse" PV_PREMIUM_DAYS=forever deploy set-premium; then fail "set-premium accepted 'forever'"; fi
player=(--account rehearsal --password rehearsal1 --character "Rehearsal Trainer")
gm=(--account rehearsalgm --password rehearsal1 --character "Rehearsal Admin")
pos=$(pt "${player[@]}" --walk east | tee /dev/stderr | sed -n 's/^POSITION //p')
[ -n "$pos" ] || fail "no position"
endstep

step "login key and password lockout"
[ "$(sudo stat -c %a /opt/pokeverse/shared/rsa.key)" = 600 ] || fail "the login key is not private"
journal | grep -q "RSA key loaded from /opt/pokeverse/shared/rsa.key" || fail "the server did not load the login key"
if PV_RSA_MODULUS="" pt "${player[@]}" --walk west --timeout 10 > /dev/null; then fail "the server accepted the open OpenTibia key"; fi
pt "${player[@]}" --walk west > /dev/null || fail "login with the login key failed"
[ "$(sudo mariadb -N pokeverse -e "SELECT password LIKE 'pbkdf2-sha256\$%' FROM accounts WHERE name = 'rehearsal'")" = 1 ] \
  || fail "the SHA-256 password was not rehashed at login"
sudo mariadb pokeverse -e "CALL pokeverse_create_account('rehearsallock', 'rehearsal1'); CALL pokeverse_create_character('rehearsallock', 'Rehearsal Lock', 1);" >/dev/null
# 6 seconds apart: faster failures from one IP trip loginTries (retryTimeout 5 seconds) first
for _ in $(seq 9); do pt --account rehearsallock --password wrong --character x --expect-login-failure > /dev/null; sleep 6; done
pt --account rehearsallock --password wrong --character x --expect-login-failure | grep -q "locked for 15 minutes" \
  || fail "ten wrong passwords did not lock the account"
sleep 6
pt --account rehearsallock --password rehearsal1 --character x --expect-login-failure | grep -q "locked" \
  || fail "the right password got into a locked account"
endstep

step "account emails: signup code, Forgot password, password and email changes, the 7-day window"
[ "$(sudo stat -c %a /opt/pokeverse/shared/mail.env)" = 600 ] || fail "the mail settings are not private"
sudo grep -q '^emailRequired = true' /opt/pokeverse/shared/config.local.lua || fail "emailRequired was not turned on"
journal | grep -q "Account emails go through localhost:2526" || fail "the server is not sending account emails"
sleep 6
python3 -u "$root/scripts/account-email-test.py" --mailbox "$mail/box" --sql "sudo mariadb pokeverse" \
  || { cat "$work/smtp.log"; fail "the account email test failed"; }
[ "$(sudo mariadb -N pokeverse -e "SELECT email_verified FROM accounts WHERE name = 'pvhealthcheck'")" = 1 ] \
  || fail "the health check account is not marked verified (it would be locked out after 7 days)"
codes=$(python3 -c 'import glob, json, re, sys
for f in glob.glob(sys.argv[1] + "/*.json"):
    for c in re.findall(r"\b\d{6}\b", json.load(open(f))["subject"]): print(c)' "$mail/box" | sort -u)
[ -n "$codes" ] || fail "no codes in the mailbox"
journal > "$work/journal.txt"
for code in $codes; do
  ! grep -qw "$code" "$work/journal.txt" || fail "a code from an email reached the server log"
done
endstep

step "GM /restart 1 with warnings, saved and started again by systemd"
before=$(restarts)
pt "${player[@]}" --walk south --stay-online 200 > "$work/hold.log" 2>&1 &
holder=$!
sleep 6
pt "${gm[@]}" --walk west --say "/restart" --say "/restart 1"
wait "$holder" || { cat "$work/hold.log"; fail "the player was not disconnected by the restart"; }
cat "$work/hold.log"
for w in "Server restart in 1 minute" "Server restart in 30 seconds" "Server restart in 10 seconds"; do
  grep -q "$w" "$work/hold.log" || fail "missing warning: $w"
done
pos=$(sed -n 's/^POSITION //p' "$work/hold.log")
wait_restarted "$before"
ctl health
pt "${player[@]}" --walk north --expect-position "$pos" | tee "$work/after.log"
pos=$(sed -n 's/^POSITION //p' "$work/after.log")
endstep

step "crash recovery"
before=$(restarts)
sudo kill -SEGV "$(systemctl show -p MainPID --value pokeverse-server.service)"
wait_restarted "$before"
ctl health
endstep

step "daily restart (time zone $PV_TIMEZONE)"
daily=$(TZ=$PV_TIMEZONE date -d "+4 min" +%H:%M)
ctl configure host=127.0.0.1 daily_restart=true "daily_time=$daily" "timezone=$PV_TIMEZONE"
sudo grep -q '^-- END DEPLOYMENT SETTINGS' /opt/pokeverse/shared/config.local.lua && sudo grep -q '^sqlPass = ' /opt/pokeverse/shared/config.local.lua \
  || fail "rewriting the deployment settings damaged the rest of config.local.lua"
deploy restart
before=$(restarts)
pt "${gm[@]}" --say "/restart" | grep -i "restart" || true
wait_restarted "$before"
journal -n 400 | grep -q "Restart: daily restart scheduled" || fail "the daily restart was not scheduled"
ctl health
endstep

step "update with players online: warning, save, new release"
mkdir -p "$work/update"
tar -C "$work/update" -xzf "$server_pkg"
second="${first}-update"
sed -i "s/^release=.*/release=$second/" "$work/update/pokeverse-server-linux/RELEASE"
tar -C "$work/update" -czf "$work/update.tar.gz" pokeverse-server-linux
pt "${player[@]}" --walk east --stay-online 300 > "$work/hold2.log" 2>&1 &
holder=$!
sleep 6
PV_SERVER_PACKAGE=$work/update.tar.gz PV_WARNING_MINUTES=1 deploy deploy
wait "$holder" || { cat "$work/hold2.log"; fail "the player was not disconnected by the update"; }
cat "$work/hold2.log"
grep -q "Server update in 1 minute" "$work/hold2.log" || fail "players were not warned about the update"
pos=$(sed -n 's/^POSITION //p' "$work/hold2.log")
[ "$(basename "$(readlink /opt/pokeverse/current)")" = "$second" ] || fail "the update is not active"
pt "${player[@]}" --walk west --expect-position "$pos"
endstep

step "broken release is rolled back automatically"
mkdir -p "$work/broken"
tar -C "$work/broken" -xzf "$server_pkg"
sed -i "s/^release=.*/release=${first}-broken/" "$work/broken/pokeverse-server-linux/RELEASE"
# Starts, but never opens the game ports: only the health check can catch it.
printf '#!/bin/sh\necho "broken build"\nexec sleep 3600\n' > "$work/broken/pokeverse-server-linux/pokeverse-server"
tar -C "$work/broken" -czf "$work/broken.tar.gz" pokeverse-server-linux
if PV_SERVER_PACKAGE=$work/broken.tar.gz HEALTH_TIMEOUT=60 deploy deploy; then
  fail "the broken release was reported as deployed"
fi
[ "$(basename "$(readlink /opt/pokeverse/current)")" = "$second" ] || fail "not rolled back to $second"
ctl health
endstep

step "manual rollback"
deploy rollback
[ "$(basename "$(readlink /opt/pokeverse/current)")" = "$first" ] || fail "manual rollback did not activate $first"
endstep

step "backup and restore"
deploy backup
pt "${player[@]}" --walk south > "$work/moved.log"
latest=$(sudo ls -1t /opt/pokeverse/backups | grep -- '-manual\.sql\.gz$' | head -1)
PV_BACKUP=$latest deploy restore
players=$(sudo mariadb -N pokeverse -e "SELECT COUNT(*) FROM players WHERE name IN ('Rehearsal Trainer', 'Rehearsal Admin', 'Health Monitor')")
[ "$players" = 3 ] || fail "characters missing after the restore"
endstep

if [ -n "$bot_pkg" ]; then
  step "Discord bot deployment (fake token: must not affect the game server)"
  set +e
  PV_BOT_PACKAGE=$bot_pkg PV_BOT_RELEASE=$bot_release DISCORD_TOKEN="MTAwMDAwMDAwMDAwMDAwMDAwMQ.GabcDE.fake-token-for-ci-tests-only-xxxxxxxxx" \
    DISCORD_APPLICATION_ID=100000000000000002 DISCORD_GUILD_ID=100000000000000001 deploy discord-deploy
  echo "bot deployment exit code: $? (a fake token cannot log in to Discord)"
  set -e
  sudo -u pokeverse test -f /opt/pokeverse/discord/shared/.env.production || fail "bot settings not written"
  [ "$(sudo stat -c %a /opt/pokeverse/discord/shared/.env.production)" = 600 ] || fail "bot settings are not private"
  sudo grep -q "^BRIDGE_SECRET=$(sudo sed -n 's/^discordBridgeSecret = "\(.*\)"/\1/p' /opt/pokeverse/shared/config.local.lua)$" \
    /opt/pokeverse/discord/shared/.env.production || fail "bridge secret not shared with the bot"
  ctl health
  endstep
fi

step "patch notes reach the Discord bot's inbox"
python3 "$root/scripts/live/patch-notes.py" --self-test
printf '%s' '{"id":"rehearsal-1","title":"Today","posts":["- Something new."]}' | ctl patch-notes-add rehearsal-1
sudo -u pokeverse test -r /opt/pokeverse/discord/shared/data/patch-notes/inbox/rehearsal-1.json || fail "the draft is not in the bot's inbox"
if printf '%s' '{"id":"other","posts":[]}' | ctl patch-notes-add rehearsal-2 2>/dev/null; then fail "an invalid draft was accepted"; fi
sudo rm -f /opt/pokeverse/discord/shared/data/patch-notes/inbox/rehearsal-1.json
endstep

step "final status"
deploy status
stats=$(deploy stats 2>&1) || { echo "$stats"; fail "the stats action failed"; }
echo "$stats"
if echo "$stats" | grep -qi "error"; then fail "the stats action hit a database error"; fi
echo "$stats" | grep -Eq "last 7 days: +[0-9]+$" || fail "the stats action shows no count of active accounts"
if journal | grep -q "MYSQL ERROR"; then journal | grep "MYSQL ERROR" | sort | uniq -c; fail "database errors in the server log"; fi
endstep
echo "REHEARSAL PASSED"
