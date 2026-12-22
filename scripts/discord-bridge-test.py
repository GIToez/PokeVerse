#!/usr/bin/env python3
"""Integration test for the Discord bridge (src/discordbridge.cpp + 056-discordBridge.lua).

Runs against a live server started with the bridge enabled. Uses real game clients
(scripts/protocol-test.py) for the chat and catch checks. Exits non-zero on failure.

  --catch-test needs the test-only talkaction from scripts/testing/ installed as
  "/bridgetest" (scripts/test-server-linux.sh does that in its temporary copy).
  --link-test needs an account with two characters (--linker) and a server started with
  a short discordBridgeLinkCodeLifetime (--code-lifetime) so expiry can be checked.
  --booster-test needs discordBridgeBoosterRewards = true with the default amounts, an
  unlinked account (--booster) and database access (--sql) to move times into the past.
  --boost-test needs discordBridgeBoostPerks = true with the default percentages and the
  /bridgetest talkaction; it leaves the server boost level at 2 for the restart check.
  --giveaway-test needs discordBridgeGiveaways = true with the default limits, an unlinked
  account with two characters (--gifter) and database access (--sql).
  --booster-disabled only checks that booster and boost perk requests are refused (features off).
"""
import argparse
import hashlib
import hmac
import importlib.util
import json
import os
import re
import shlex
import socket
import subprocess
import struct
import sys
import threading
import time

here = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("protocol_test", os.path.join(here, "protocol-test.py"))
pt = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pt)

failures = []


def check(name, condition, detail=""):
    print(("PASS  " if condition else "FAIL  ") + name + (("  (" + detail + ")") if detail and not condition else ""))
    if not condition:
        failures.append(name)


class Bridge:
    def __init__(self, host, port, secret, timeout=10):
        self.sock = socket.create_connection((host, port), timeout=timeout)
        self.buf = b""
        self.events = []
        self.responses = {}
        self.next_id = 0
        hello = self.read()
        self.hello = hello
        if secret is not None:
            mac = hmac.new(secret.encode(), hello["nonce"].encode(), hashlib.sha256).hexdigest()
            self.send({"type": "auth", "hmac": mac})
            self.welcome = self.read()

    def send(self, obj):
        self.sock.sendall((json.dumps(obj) + "\n").encode())

    def read(self, timeout=10):
        self.sock.settimeout(timeout)
        while b"\n" not in self.buf:
            chunk = self.sock.recv(65536)
            if not chunk:
                return None
            self.buf += chunk
        line, self.buf = self.buf.split(b"\n", 1)
        return json.loads(line)

    def pump(self, seconds):
        """Reads messages for up to `seconds`, storing events/responses."""
        end = time.time() + seconds
        while time.time() < end:
            try:
                msg = self.read(timeout=max(0.05, end - time.time()))
            except socket.timeout:
                break
            if msg is None:
                raise RuntimeError("bridge closed the connection")
            if msg["type"] == "event":
                self.events.append(msg)
            elif msg["type"] == "response":
                self.responses[msg["requestId"]] = msg
            elif msg["type"] == "ping":
                self.send({"type": "pong"})

    def request(self, method, params=None, timeout=10):
        self.next_id += 1
        rid = "t%d" % self.next_id
        self.send({"type": "request", "requestId": rid, "method": method, "params": params or {}})
        end = time.time() + timeout
        while rid not in self.responses and time.time() < end:
            self.pump(0.2)
        return self.responses.pop(rid, None)

    def events_of(self, kind, **fields):
        return [e for e in self.events if e["event"]["kind"] == kind
                and all(e["event"].get(k) == v for k, v in fields.items())]

    def wait_event(self, predicate, timeout):
        end = time.time() + timeout
        while time.time() < end:
            for e in self.events:
                if predicate(e["event"]):
                    return e
            self.pump(0.2)
        return None


class Player:
    def __init__(self, args, account, password, character):
        a = argparse.Namespace(host=args.host, login_port=args.login_port, account=account, password=password,
                               timeout=30)
        chars = pt.login(a)
        name, world, ip, port = [c for c in chars if c[0] == character][0]
        a.character = character
        self.conn, self.id, self.pos = pt.enter_game(a, args.host, port)
        self.packets = []
        self.lock = threading.Lock()
        self.closed = threading.Event()
        threading.Thread(target=self._keepalive, daemon=True).start()

    def _keepalive(self):
        # Idle test clients would otherwise be disconnected for not answering pings.
        while not self.closed.wait(10):
            try:
                self.send(b"\x1e")
            except OSError:
                return

    def send(self, payload):
        with self.lock:
            self.conn.send(payload)

    def open_channel(self, channel_id):
        self.send(struct.pack("<BH", 0x98, channel_id))

    def say(self, text):
        self.send(struct.pack("<BB", 0x96, 1) + pt.pstr(text))

    def say_channel(self, channel_id, text):
        self.send(struct.pack("<BBH", 0x96, 7, channel_id) + pt.pstr(text))

    def collect(self, seconds):
        self.packets += pt.drain(self.conn, seconds)

    def received(self, needle):
        return any(needle in p for p in self.packets)

    def logout(self):
        self.send(b"\x14")

    def command(self, text, seconds=1.5):
        """Says a talkaction and returns everything the server sent meanwhile, as text."""
        start = len(self.packets)
        self.say(text)
        self.collect(seconds)
        return b"\n".join(self.packets[start:]).decode("latin-1")

    def text_reply(self, text, prefix, seconds=1.5):
        """Says a talkaction and returns the first server text starting with prefix. A packet can hold
        several messages back to back, so the text ends where its length prefix says."""
        start = len(self.packets)
        self.say(text)
        self.collect(seconds)
        needle = prefix.encode("latin-1")
        for packet in self.packets[start:]:
            at = packet.find(needle)
            if at >= 2:
                length = struct.unpack_from("<H", packet, at - 2)[0]
                return packet[at:at + length].decode("latin-1")
        return ""

    def link_code(self):
        text = self.command("!discord link")
        m = re.search(r"link code is ([0-9A-Z]{4}-[0-9A-Z]{4})", text)
        return (m.group(1) if m else None), text

    def close(self):
        self.closed.set()
        self.conn.close()


DISCORD_A = "1234567890123456789"   # above 2^53: must survive without precision loss
DISCORD_B = "98765432109876543210"
DISCORD_C = "11111111111111111"
DISCORD_D = "22222222222222222222"
DISCORD_E = "33333333333333333"
DISCORD_F = "44444444444444444"
WEEK = 7 * 24 * 3600


def logout_event(b, character, timeout=15):
    e = b.wait_event(lambda ev: ev["kind"] == "player_logout" and ev["character"] == character, timeout)
    if e:
        b.events.remove(e)
    return e and e["event"]


def link_tests(b, args, boot, listener, speaker, trainer, speaker_name):
    account, password, first, second = args.linker.split(":", 3)

    # Linking from the second character still makes the first-created character the main.
    linker = Player(args, account, password, second)
    linker.collect(1.5)
    text = linker.command("!discord status")
    check("in-game status: not linked", "is not linked" in text, text)
    code, text = linker.link_code()
    check("!discord link shows a code", code is not None, text)
    again = linker.command("!discord link")
    check("code requests are rate limited", "too recently" in again, again)

    r = b.request("link.redeem", {"discordUserId": "12ab", "code": code})
    check("link.redeem rejects invalid Discord ids", r and not r["ok"] and r["error"]["code"] == "invalid_params", str(r))
    r = b.request("link.redeem", {"discordUserId": DISCORD_A, "code": "AAAA-AAAA"})
    check("link.redeem rejects a wrong code", r and not r["ok"] and r["error"]["code"] == "invalid_code", str(r))
    r = b.request("link.redeem", {"discordUserId": DISCORD_A, "code": code.lower().replace("-", " ")})
    res = r and r.get("result") or {}
    check("link.redeem links the account (code is case and separator insensitive)",
          r and r["ok"] and res.get("linked") and res.get("discordUserId") == DISCORD_A
          and res.get("main", {}).get("name") == first and res.get("characterCount") == 2
          and isinstance(res.get("premium"), bool), str(r))
    check("link.redeem groupIds includes Tutor (group 2)",
          isinstance(res.get("groupIds"), list) and 2 in res.get("groupIds", []), str(r))
    check("link results never contain account ids or names",
          "accountId" not in res and account not in json.dumps(res), str(res))
    linker.collect(1)
    check("online character is told about the link", linker.received(b"now linked to Discord"))
    r = b.request("link.redeem", {"discordUserId": DISCORD_B, "code": code})
    check("a code works only once", r and not r["ok"] and r["error"]["code"] == "invalid_code", str(r))
    r = b.request("link.redeem", {"discordUserId": DISCORD_A, "code": "BBBB-BBBB"})
    check("a linked Discord user can't link a second account",
          r and not r["ok"] and r["error"]["code"] == "already_linked", str(r))
    text = linker.command("!discord link")
    check("!discord link refuses an already linked account", "already linked" in text, text)
    text = linker.command("!discord status")
    check("in-game status: linked", "is linked to Discord since" in text, text)

    r = b.request("link.account", {"discordUserId": DISCORD_A})
    check("link.account", r and r["ok"] and r["result"]["linked"] and r["result"]["main"]["name"] == first
          and r["result"]["mainChanged"] is False, str(r))
    r = b.request("link.account", {"discordUserId": DISCORD_B})
    check("link.account for an unlinked user", r and r["ok"] and r["result"] == {"linked": False}, str(r))
    r = b.request("link.characters", {"discordUserId": DISCORD_A})
    chars = r and r.get("ok") and r["result"]["characters"] or []
    check("link.characters lists the account's characters with the main marked",
          [c["name"] for c in chars] == [first, second] and chars[0]["main"] and not chars[1]["main"]
          and chars[1]["online"] and all(c.get("vocation") for c in chars), str(r))
    r = b.request("link.setMain", {"discordUserId": DISCORD_A, "character": speaker_name})
    check("link.setMain refuses a character of another account",
          r and not r["ok"] and r["error"]["code"] == "not_owned", str(r))
    r = b.request("link.setMain", {"discordUserId": DISCORD_A, "character": second.upper()})
    check("link.setMain", r and r["ok"] and r["result"]["main"]["name"] == second, str(r))
    r = b.request("link.list", {"limit": 50})
    check("link.list includes the link", r and r["ok"]
          and any(x["discordUserId"] == DISCORD_A and x["main"]["name"] == second for x in r["result"]["links"]), str(r))

    # Rapid reconnect to the same character keeps the session: no second login, no logout.
    logins = len(b.events_of("player_login", character=second))
    again = Player(args, account, password, second)
    again.collect(2)
    b.pump(1)
    check("reconnect keeps the session (no extra login or logout)",
          len(b.events_of("player_login", character=second)) == logins and not b.events_of("player_logout", character=second))
    linker.close()

    # Client logout, then a deleted main falls back to the first character.
    again.logout()
    ev = logout_event(b, second)
    check("player_logout after a client logout", ev is not None and ev.get("reason") == "logout"
          and ev.get("sessionId", "").startswith(boot + "-s") and ev.get("duration", -1) >= 0
          and ev.get("logoutTime", 0) >= ev.get("loginTime", 1) and "ip" not in ev, str(ev))
    again.close()
    time.sleep(1)
    acc = argparse.Namespace(host=args.host, login_port=args.login_port, timeout=30)
    ok, message = account_request(acc, 3, account, password, second)
    check("character deleted through the account service", ok, message)
    e = b.wait_event(lambda ev: ev["kind"] == "account_characters" and ev.get("change") == "deleted", 10)
    check("account_characters event for the linked account", e is not None
          and e["event"]["discordUserId"] == DISCORD_A and e["event"]["character"] == second, str(e))
    r = b.request("link.account", {"discordUserId": DISCORD_A})
    check("deleted main falls back to the first character", r and r["ok"]
          and r["result"]["main"]["name"] == first and r["result"]["mainChanged"] is True
          and r["result"]["characterCount"] == 1, str(r))
    check("groupIds after deleting the second character is still Tutor",
          r["result"].get("groupIds") == [2], str(r))
    r = b.request("link.account", {"discordUserId": DISCORD_A})
    check("the fallback main is saved", r and r["ok"] and r["result"]["mainChanged"] is False, str(r))

    # Unlinking in game needs a confirmation and tells the bot.
    linker = Player(args, account, password, first)
    linker.collect(1.5)
    text = linker.command("!discord unlink")
    check("!discord unlink asks for confirmation", "unlink confirm" in text, text)
    check("nothing is unlinked before confirming", b.request("link.account", {"discordUserId": DISCORD_A})["result"]["linked"])
    text = linker.command("!discord unlink confirm")
    e = b.wait_event(lambda ev: ev["kind"] == "account_link" and ev.get("action") == "unlinked", 10)
    check("in-game unlink emits account_link", e is not None and e["event"]["discordUserId"] == DISCORD_A
          and e["event"]["scope"] == "account", str(e) + " " + text)
    r = b.request("link.account", {"discordUserId": DISCORD_A})
    check("account is unlinked", r and r["ok"] and r["result"] == {"linked": False}, str(r))

    # Kick reason.
    speaker.say("/kick " + first)
    ev = logout_event(b, first)
    check("player_logout reason kick", ev is not None and ev.get("reason") == "kick", str(ev))
    linker.close()

    # Unlink requested from Discord.
    code, text = speaker.link_code()
    r = b.request("link.redeem", {"discordUserId": DISCORD_B, "code": code})
    check("second account links", r and r["ok"] and r["result"]["main"]["name"] == speaker_name, str(r))
    r = b.request("link.unlink", {"discordUserId": DISCORD_B})
    check("link.unlink", r and r["ok"] and r["result"] == {"unlinked": True}, str(r))
    r = b.request("link.unlink", {"discordUserId": DISCORD_B})
    check("link.unlink is idempotent", r and r["ok"] and r["result"] == {"unlinked": False}, str(r))
    speaker.collect(1)
    check("online character is told about the unlink", speaker.received(b"no longer linked to Discord"))

    # Expiry, then brute-force lockout.
    if args.code_lifetime:
        code, text = listener.link_code()
        check("code for the expiry check", code is not None, text)
        time.sleep(args.code_lifetime + 2)
        r = b.request("link.redeem", {"discordUserId": DISCORD_C, "code": code})
        check("an expired code is refused", r and not r["ok"] and r["error"]["code"] == "expired", str(r))
    codes = []
    for i in range(6):
        r = b.request("link.redeem", {"discordUserId": DISCORD_C, "code": "ZZZZ-ZZZ%d" % i})
        codes.append(r and r.get("error", {}).get("code"))
    check("repeated wrong codes lock the Discord user", codes == ["invalid_code"] * 5 + ["locked"], str(codes))


def booster_tests(b, args):
    def sql(statement):
        out = subprocess.run(shlex.split(args.sql) + ["-N", "-e", statement], check=True, capture_output=True, text=True)
        return out.stdout.strip()

    def week(discord_id, since, n, boosts=0):
        return b.request("booster.week", {"discordUserId": discord_id, "boostSince": since, "week": n,
                                          "serverBoosts": boosts})

    def error(r):
        return r and not r["ok"] and r["error"]["code"]

    account, password, character = args.booster.split(":", 2)
    check("welcome lists boosterRewards", "boosterRewards" in b.welcome.get("features", []), str(b.welcome))
    r = b.request("booster.rules")
    check("booster.rules returns the configured amounts and perks", r and r["ok"] and r["result"] ==
          {"weekly": 1, "loyaltyEvery": 4, "loyalty": 1, "yearlyEvery": 52, "yearly": 15, "communityEvery": 5,
           "communityMax": 5, "perks": PERKS if args.boost_test else []}, str(r))

    now = int(time.time())
    since = now - 60 * WEEK
    for params, name in (({"discordUserId": "12ab", "boostSince": since, "week": 2}, "a bad Discord id"),
                         ({"discordUserId": DISCORD_D, "boostSince": 0, "week": 2}, "boostSince 0"),
                         ({"discordUserId": DISCORD_D, "boostSince": now + 3600, "week": 2}, "a future boostSince"),
                         ({"discordUserId": DISCORD_D, "boostSince": since, "week": 0}, "week 0"),
                         ({"discordUserId": DISCORD_D, "boostSince": since, "week": 5201}, "week 5201"),
                         ({"discordUserId": DISCORD_D, "boostSince": since, "week": 2.5}, "a fractional week"),
                         ({"discordUserId": DISCORD_D, "boostSince": str(since), "week": 2}, "boostSince as text"),
                         ({"discordUserId": DISCORD_D, "boostSince": since, "week": 2, "serverBoosts": -1},
                          "serverBoosts -1"),
                         ({"discordUserId": DISCORD_D, "boostSince": since, "week": 2, "serverBoosts": 1001},
                          "serverBoosts 1001"),
                         ({"discordUserId": DISCORD_D, "boostSince": since, "week": 2, "serverBoosts": 2.5},
                          "fractional serverBoosts"),
                         ({"discordUserId": DISCORD_D, "boostSince": since, "week": 2, "serverBoosts": "3"},
                          "serverBoosts as text")):
        r = b.request("booster.week", params)
        check("booster.week rejects " + name, error(r) == "invalid_params", str(r))
    check("booster.week refuses an unlinked user", error(week(DISCORD_D, since, 2)) == "not_linked")
    r = b.request("booster.week", {"discordUserId": DISCORD_D, "boostSince": since, "week": 2, "serverBoosts": 0,
                                   "total": 1000, "community": 1000})
    check("amounts in the request are ignored (still not_linked)", error(r) == "not_linked", str(r))

    booster = Player(args, account, password, character)
    booster.collect(1.5)
    code, text = booster.link_code()
    r = b.request("link.redeem", {"discordUserId": DISCORD_D, "code": code})
    check("booster account links", r and r["ok"], str(r))
    account_id = sql("SELECT id FROM accounts WHERE name = '%s'" % account)
    sql("UPDATE discord_account_links SET linked_at = %d WHERE account_id = %s" % (now - int(58.5 * WEEK), account_id))

    def coins():
        return int(sql("SELECT soulcoins FROM accounts WHERE id = %s" % account_id))

    before = coins()
    r = week(DISCORD_D, since, 1, 14)
    check("a week completed before the link is paid too", r and r["ok"] and r["result"]["deposited"]
          and r["result"]["total"] == 1, str(r))
    check("soulcoins rose for the week before the link", coins() == before + 1, "%d -> %d" % (before, coins()))
    start = coins()
    check("a week that is not complete is refused", error(week(DISCORD_D, since, 61)) == "not_due")
    r = week(DISCORD_D, since, 2, 14)
    check("a due week deposits 1 Verse Orb (no community bonus off loyalty weeks)", r and r["ok"] and r["result"] ==
          {"deposited": True, "week": 2, "weekly": 1, "loyalty": 0, "yearly": 0, "community": 0, "total": 1}, str(r))
    check("soulcoins rose by the total", coins() == start + 1, "%d -> %d" % (start, coins()))
    booster.collect(1)
    check("the online character is thanked in game",
          booster.received(b"Thank you for boosting the PokeVerse Discord! 1 Verse Orb was added to your Verse Orb balance (spend it in the Store)."))
    r = week(DISCORD_D, since, 2, 500)
    check("the same week again is not paid twice", r and r["ok"] and r["result"] ==
          {"deposited": False, "week": 2, "weekly": 1, "loyalty": 0, "yearly": 0, "community": 0, "total": 1}, str(r))
    check("soulcoins unchanged after the repeat", coins() == start + 1)
    r = week(DISCORD_D, since, 4, 14)
    check("week 4 with 14 server boosts pays 1 + 1 + 2 = 4", r and r["ok"] and r["result"] ==
          {"deposited": True, "week": 4, "weekly": 1, "loyalty": 1, "yearly": 0, "community": 2, "total": 4}, str(r))
    r = week(DISCORD_D, since, 4, 100)
    check("week 4 again keeps the stored amounts", r and r["ok"] and not r["result"]["deposited"]
          and r["result"]["community"] == 2 and r["result"]["total"] == 4, str(r))
    r = week(DISCORD_D, since, 8, 100)
    check("week 8 with 100 server boosts caps the community bonus at 5", r and r["ok"] and r["result"] ==
          {"deposited": True, "week": 8, "weekly": 1, "loyalty": 1, "yearly": 0, "community": 5, "total": 7}, str(r))
    r = week(DISCORD_D, since, 52, 14)
    check("week 52 with 14 server boosts pays 1 + 1 + 15 + 2 = 19", r and r["ok"] and r["result"] ==
          {"deposited": True, "week": 52, "weekly": 1, "loyalty": 1, "yearly": 15, "community": 2, "total": 19}, str(r))
    check("soulcoins rose by 1 + 4 + 7 + 19", coins() == start + 31, "%d -> %d" % (start, coins()))
    stored = sql("SELECT CONCAT(community, ',', server_boosts) FROM discord_booster_rewards "
                 "WHERE discord_user_id = '%s' AND week = 8" % DISCORD_D)
    check("the ledger keeps the community bonus and the reported boost count", stored == "5,100", stored)

    check("an older streak is refused", error(week(DISCORD_D, now - 100 * WEEK, 50)) == "stale_streak")
    check("a streak that started before the last payout is refused",
          error(week(DISCORD_D, since + 10, 59)) == "stale_streak")
    sql("UPDATE discord_booster_rewards SET created_at = created_at - %d WHERE discord_user_id = '%s'" % (2 * WEEK, DISCORD_D))
    fresh = now - WEEK - 100
    r = week(DISCORD_D, fresh, 1)
    check("a new streak that started after the last payout is paid", r and r["ok"] and r["result"]["deposited"]
          and r["result"]["total"] == 1, str(r))
    check("the replaced streak is now stale", error(week(DISCORD_D, since, 56)) == "stale_streak")
    check("soulcoins total after the new streak", coins() == start + 32, "%d -> %d" % (start, coins()))
    rows = sql("SELECT COUNT(*), SUM(total) FROM discord_booster_rewards WHERE discord_user_id = '%s'" % DISCORD_D)
    # the week from before the link, then weeks 2, 4, 8 and 52, and the new streak's week 1
    check("the ledger holds one row per paid week", rows.split() == ["6", "33"], rows)

    r = b.request("link.unlink", {"discordUserId": DISCORD_D})
    check("booster account unlinks", r and r["ok"] and r["result"] == {"unlinked": True}, str(r))
    check("after unlinking, weeks are not_linked", error(week(DISCORD_D, fresh, 1)) == "not_linked")
    booster.close()


def giveaway_tests(b, args):
    def sql(statement):
        out = subprocess.run(shlex.split(args.sql) + ["-N", "-e", statement], check=True, capture_output=True, text=True)
        return out.stdout.strip()

    def error(r):
        return r and not r["ok"] and r["error"]["code"]

    def result(r):
        return (r and r["ok"] and r["result"]) or {}

    account, password, first, second = args.gifter.split(":", 3)
    r = b.request("giveaway.rules")
    check("giveaway.rules returns the configured limits", result(r) ==
          {"minLevel": 20, "minDays": 3, "maxOrbs": 500, "maxItems": 100, "currency": "Verse Orbs"}, str(r))

    r = b.request("giveaway.prize", {"kind": "orbs", "amount": 10})
    check("giveaway.prize names Verse Orbs", result(r).get("text") == "10 Verse Orbs", str(r))
    r = b.request("giveaway.prize", {"kind": "item", "item": "Rare Candy", "amount": 3})
    check("giveaway.prize finds an item by name", result(r).get("itemId") == 14463
          and result(r).get("text") == "3x rare candy", str(r))
    r = b.request("giveaway.prize", {"kind": "item", "item": "14463", "amount": 1})
    check("giveaway.prize finds an item by id", result(r).get("itemId") == 14463, str(r))
    for params, name in (({"kind": "orbs", "amount": 0}, "0 Verse Orbs"),
                         ({"kind": "orbs", "amount": 501}, "more Verse Orbs than the limit"),
                         ({"kind": "orbs", "amount": 2.5}, "fractional Verse Orbs"),
                         ({"kind": "item", "item": "no such item at all", "amount": 1}, "an unknown item"),
                         ({"kind": "item", "item": "rare candy", "amount": 101}, "more items than the limit"),
                         ({"kind": "pokemon", "amount": 1}, "an unknown kind")):
        check("giveaway.prize rejects " + name, error(b.request("giveaway.prize", params)) == "invalid_prize")

    r = b.request("giveaway.check", {"discordUserId": DISCORD_E})
    check("giveaway.check: an unlinked user may not enter", result(r) == {"eligible": False, "reason": "not_linked"}, str(r))
    check("giveaway.check rejects a bad Discord id",
          error(b.request("giveaway.check", {"discordUserId": "12ab"})) == "invalid_params")
    check("giveaway.check rejects a bad minLevel",
          error(b.request("giveaway.check", {"discordUserId": DISCORD_E, "minLevel": -1})) == "invalid_params")

    gifter = Player(args, account, password, first)
    gifter.collect(1.5)
    code, text = gifter.link_code()
    r = b.request("link.redeem", {"discordUserId": DISCORD_E, "code": code})
    check("giveaway account links", r and r["ok"], str(r))
    gifter.logout()
    gifter.collect(1)
    gifter.close()
    check("the giveaway character logs out", logout_event(b, first, 60) is not None)
    account_id = sql("SELECT id FROM accounts WHERE name = '%s'" % account)
    first_id = sql("SELECT id FROM players WHERE name = '%s'" % first)
    second_id = sql("SELECT id FROM players WHERE name = '%s'" % second)
    sql("UPDATE players SET level = 3 WHERE account_id = %s" % account_id)
    r = b.request("giveaway.check", {"discordUserId": DISCORD_E})
    check("giveaway.check: below the minimum level", result(r).get("reason") == "level" and result(r).get("level") == 3, str(r))
    sql("UPDATE players SET level = 25 WHERE id = %s" % second_id)
    r = b.request("giveaway.check", {"discordUserId": DISCORD_E})
    check("giveaway.check: one day played is not enough", result(r).get("reason") == "days"
          and result(r).get("level") == 25 and result(r).get("days") == 1, str(r))
    now = int(time.time())
    sql("INSERT INTO datalog_logins (player_id, date, ip) VALUES (%s, %d, 16777343), (%s, %d, 16777343), (%s, %d, 16777343)"
        % (first_id, now - 86400, second_id, now - 2 * 86400, second_id, now - 2 * 86400 + 60))
    r = b.request("giveaway.check", {"discordUserId": DISCORD_E})
    res = result(r)
    check("giveaway.check: eligible at level 25 with 3 days", res.get("eligible") is True and res.get("days") == 3
          and len(res.get("ipKey", "")) == 16 and len(res.get("accountKey", "")) == 16, str(r))
    check("giveaway.check never sends the IP address", "127.0.0.1" not in json.dumps(r) and "16777343" not in json.dumps(r))
    r = b.request("giveaway.check", {"discordUserId": DISCORD_E, "linkedBefore": now - 3600})
    check("giveaway.check: linked after the giveaway started", result(r).get("reason") == "linked_late", str(r))
    r = b.request("giveaway.check", {"discordUserId": DISCORD_E, "minLevel": 30, "minDays": 0})
    check("giveaway.check: a giveaway's own minimum level", result(r).get("reason") == "level", str(r))
    r = b.request("giveaway.check", {"discordUserId": DISCORD_E, "minLevel": 0, "minDays": 0})
    check("giveaway.check: no minimums", result(r).get("eligible") is True, str(r))
    sql("UPDATE players SET group_id = 2 WHERE id = %s" % second_id)
    r = b.request("giveaway.check", {"discordUserId": DISCORD_E})
    check("giveaway.check: staff may not enter", result(r).get("reason") == "staff", str(r))
    sql("UPDATE players SET group_id = 1 WHERE id = %s" % second_id)

    def coins():
        return int(sql("SELECT soulcoins FROM accounts WHERE id = %s" % account_id))

    def award(giveaway, prize, deliver="main", user=DISCORD_E):
        return b.request("giveaway.award", {"giveawayId": giveaway, "discordUserId": user, "prize": prize,
                                            "title": "Test giveaway", "deliver": deliver})

    before = coins()
    r = award("test-orbs", {"kind": "orbs", "amount": 10})
    check("giveaway.award pays Verse Orbs", result(r) == {"awarded": True, "status": "paid", "text": "10 Verse Orbs"}, str(r))
    check("soulcoins rose by 10", coins() == before + 10, "%d -> %d" % (before, coins()))
    r = award("test-orbs", {"kind": "orbs", "amount": 10})
    check("the same award again is not paid twice", result(r).get("awarded") is False and coins() == before + 10, str(r))
    r = award("test-orbs", {"kind": "orbs", "amount": 400})
    check("a repeat with another prize keeps the first", result(r).get("text") == "10 Verse Orbs" and coins() == before + 10, str(r))
    check("giveaway.award rejects a bad giveaway id",
          error(award("has space", {"kind": "orbs", "amount": 1})) == "invalid_params")
    check("giveaway.award rejects a bad prize", error(award("test-bad", {"kind": "orbs", "amount": 0})) == "invalid_prize")
    check("giveaway.award refuses an unlinked user",
          error(award("test-unlinked", {"kind": "orbs", "amount": 1}, user=DISCORD_F)) == "not_linked")
    sql("UPDATE discord_account_links SET discord_user_id = '%s' WHERE account_id = %s" % (DISCORD_F, account_id))
    check("one account wins once per giveaway, whatever Discord user it is linked to",
          error(award("test-orbs", {"kind": "orbs", "amount": 10}, user=DISCORD_F)) == "already_won")
    sql("UPDATE discord_account_links SET discord_user_id = '%s' WHERE account_id = %s" % (DISCORD_E, account_id))

    r = award("test-main", {"kind": "item", "item": "rare candy", "amount": 3})
    check("an item prize for an offline main character waits for its login", result(r) ==
          {"awarded": True, "status": "pending", "character": first, "text": "3x rare candy"}, str(r))

    r = award("test-hold", {"kind": "item", "item": "rare candy", "amount": 2}, deliver="hold")
    check("a held item prize waits for a claim", result(r).get("status") == "pending" and "character" not in result(r), str(r))
    r = b.request("giveaway.pending", {"discordUserId": DISCORD_E})
    prizes = result(r).get("prizes", [])
    check("giveaway.pending lists them", [p["text"] for p in prizes] == ["3x rare candy", "2x rare candy"]
          and prizes[1]["giveawayId"] == "test-hold", str(r))
    check("giveaway.claim refuses a character of another account",
          error(b.request("giveaway.claim", {"discordUserId": DISCORD_E, "character": "Bridge Trainer"})) == "not_found")
    r = b.request("giveaway.claim", {"discordUserId": DISCORD_E, "character": second.lower()})
    check("giveaway.claim to an offline character sends them at its login", result(r) ==
          {"character": second, "delivered": [], "waiting": 0, "atLogin": ["3x rare candy", "2x rare candy"]}, str(r))

    award("test-ingame", {"kind": "item", "item": "rare candy", "amount": 1}, deliver="hold")
    sql("UPDATE discord_giveaway_prizes SET player_id = NULL WHERE giveaway_id = 'test-ingame'")
    gifter = Player(args, account, password, second)
    gifter.collect(5)
    text = b"\n".join(gifter.packets).decode("latin-1")
    check("at login the claimed prizes arrive", "Discord giveaway: 3x rare candy arrived in your" in text
          and "Discord giveaway: 2x rare candy arrived in your" in text, text[-400:])
    check("at login the trainer hears of the prize still waiting", "You have 1 Discord prize waiting" in text, text[-400:])
    text = gifter.command("!claim", 2)
    check("!claim in game delivers the waiting prize", "Discord giveaway: 1x rare candy arrived in your" in text, text[-300:])
    text = gifter.command("!claim", 1.5)
    check("!claim with nothing waiting says so", "You have no Discord giveaway prizes waiting" in text, text[-300:])
    r = b.request("giveaway.pending", {"discordUserId": DISCORD_E})
    check("nothing waits after the claims", result(r).get("prizes") == [], str(r))
    rows = sql("SELECT GROUP_CONCAT(status ORDER BY id) FROM discord_giveaway_prizes WHERE account_id = %s" % account_id)
    check("the ledger holds one row per prize", rows == "paid,delivered,delivered,delivered", rows)

    # in-game notices
    soon = int(time.time()) + 3600
    notice = {"id": "test-notice", "title": "Test Giveaway", "prize": "1 Verse Orb", "kind": "timed", "endsAt": soon, "minLevel": 20}
    start = len(gifter.packets)
    r = b.request("giveaway.announce", {"event": "start", "giveaway": notice})
    gifter.collect(1.5)
    text = b"\n".join(gifter.packets[start:]).decode("latin-1")
    check("giveaway.announce start tells the trainers in the game", result(r).get("told", 0) >= 1
          and "Discord giveaway: 1 Verse Orb (Test Giveaway), ends in 60 minutes!" in text
          and "Your account is linked: enter in #giveaways" in text, str(r) + " " + text[-400:])
    start = len(gifter.packets)
    b.request("giveaway.announce", {"event": "reminder", "giveaway": notice})
    gifter.collect(1.5)
    text = b"\n".join(gifter.packets[start:]).decode("latin-1")
    check("giveaway.announce reminder says it ends soon", "Discord giveaway ending soon: 1 Verse Orb" in text, text[-300:])
    start = len(gifter.packets)
    r = b.request("giveaway.announce", {"event": "end", "giveaway": dict(notice, id="test-main", prize="3x rare candy")})
    gifter.collect(1.5)
    text = b"\n".join(gifter.packets[start:]).decode("latin-1")
    check("giveaway.announce end names the winners", result(r).get("winners") == 1
          and ("Congratulations to %s, who won 3x rare candy in the Discord giveaway (Test Giveaway)!" % second) in text,
          str(r) + " " + text[-300:])
    check("giveaway.announce refuses an unknown event",
          error(b.request("giveaway.announce", {"event": "party", "giveaway": notice})) == "invalid_params")
    r = b.request("giveaway.announce", {"event": "sync", "open": [notice]})
    check("giveaway.announce sync tells nobody", result(r) == {"told": 0}, str(r))

    gifter.logout()
    gifter.collect(1)
    gifter.close()
    check("the second giveaway character logs out", logout_event(b, second, 60) is not None)
    gifter = Player(args, account, password, second)
    gifter.collect(5)
    text = b"\n".join(gifter.packets).decode("latin-1")
    check("at login a trainer hears of the open giveaways", "Discord giveaway: 1 Verse Orb (Test Giveaway), ends in" in text, text[-400:])
    b.request("giveaway.announce", {"event": "cancel", "giveaway": notice})
    gifter.logout()
    gifter.collect(1)
    gifter.close()
    check("the second giveaway character logs out again", logout_event(b, second, 60) is not None)
    r = b.request("link.unlink", {"discordUserId": DISCORD_E})
    check("giveaway account unlinks", r and r["ok"], str(r))


def leaderboard_tests(b, args):
    """After giveaway_tests: the gift account is unlinked again, with Gift Second at level 25."""
    def sql(statement):
        out = subprocess.run(shlex.split(args.sql) + ["-N", "-e", statement], check=True, capture_output=True, text=True)
        return out.stdout.strip()

    def result(r):
        return (r and r["ok"] and r["result"]) or {}

    account, password, first, second = args.gifter.split(":", 3)
    check("leaderboard.get rejects an unknown board",
          (b.request("leaderboard.get", {"board": "money"}) or {}).get("error", {}).get("code") == "invalid_params")
    r = result(b.request("leaderboard.get", {"board": "trainers"}))
    names = [e["name"] for e in r.get("entries", [])]
    check("leaderboard.get: the top trainers, best first", second in names and r.get("unit") == "Level"
          and [e["rank"] for e in r["entries"]] == list(range(1, len(names) + 1)), str(r)[:400])
    check("leaderboard.get leaves staff out", "Bridge Staff" not in names, str(names))

    # linked straight in the table: the account asked for a link code moments ago (giveaway checks)
    second_id = sql("SELECT id FROM players WHERE name = '%s'" % second)
    account_id = sql("SELECT id FROM accounts WHERE name = '%s'" % account)
    other_id = sql("SELECT id FROM players WHERE name = 'Quest Greeter'")
    now = int(time.time())
    sql("INSERT INTO discord_account_links (account_id, discord_user_id, linked_at, updated_at) VALUES (%s, '%s', %d, %d)"
        % (account_id, DISCORD_E, now, now))

    r = result(b.request("leaderboard.get", {"board": "week_catches"}))
    week = r.get("weekStart", 0)
    check("leaderboard.get: a weekly board has its week", week > 0 and r.get("weekEnd", 0) - week in (604800, 601200, 608400), str(r)[:300])
    last = week - 604800
    sql("INSERT INTO discord_leaderboard_weekly (week, board, player_id, value, updated_at) VALUES "
        "(%d, 'catches', %s, 9, %d), (%d, 'catches', %s, 12, %d), (%d, 'quests', %s, 4, %d), (%d, 'catches', %s, 30, %d) "
        "ON DUPLICATE KEY UPDATE value = VALUES(value)"
        % (last, second_id, now, last, other_id, now, last, second_id, now, week, second_id, now))
    r = result(b.request("leaderboard.get", {"board": "week_catches", "discordUserId": DISCORD_E}))
    check("leaderboard.get: this week's catches, and the asker's place", r.get("entries", [{}])[0].get("name") == second
          and r["entries"][0].get("value") == 30 and r["entries"][0].get("discordUserId") == DISCORD_E
          and r.get("you", {}).get("rank") == 1, str(r)[:400])

    coins = int(sql("SELECT soulcoins FROM accounts WHERE id = %s" % account_id))
    r = result(b.request("leaderboard.payout", {}))
    boards = {x["board"]: x["winners"] for x in r.get("boards", [])}
    catches = boards.get("week_catches", [])
    check("leaderboard.payout: an unlinked trainer's place goes to the next linked one",
          len(catches) == 1 and catches[0]["name"] == second and catches[0]["place"] == 1 and catches[0]["value"] == 9, str(catches))
    texts = [p["text"] for p in (catches[0]["prizes"] if catches else [])]
    check("leaderboard.payout: 1st place gets 1 Verse Orb, 2 Rare Candy and 10 Ultra Balls",
          texts == ["1 Verse Orb", "2x rare candy", "10x ultra ball"], str(texts))
    quests = boards.get("week_quests", [])
    qtexts = [p["text"] for p in (quests[0]["prizes"] if quests else [])]
    check("leaderboard.payout: the Verse Orb only once a week, the items on every board", qtexts == ["2x rare candy", "10x ultra ball"], str(qtexts))
    check("leaderboard.payout: the orb is on the account", int(sql("SELECT soulcoins FROM accounts WHERE id = %s" % account_id)) == coins + 1)
    raw = b.request("leaderboard.payout", {}, timeout=20)
    again = result(raw)
    check("leaderboard.payout again pays nothing new", int(sql("SELECT soulcoins FROM accounts WHERE id = %s" % account_id)) == coins + 1
          and again.get("weekStart") == r.get("weekStart") and len(again.get("boards", [])) == 3, str(raw)[:500])
    rows = int(sql("SELECT COUNT(*) FROM discord_giveaway_prizes WHERE account_id = %s AND giveaway_id LIKE 'lb-%%'" % account_id))
    check("leaderboard.payout: five prizes in the ledger", rows == 5, str(rows))

    sql("INSERT INTO player_storage (player_id, `key`, value) VALUES (%s, 7109, '2') ON DUPLICATE KEY UPDATE value = '2'" % second_id)
    r = result(b.request("leaderboard.get", {"board": "week_catches"}))
    check("leaderboard.get leaves out trainers who hide their statistics", all(e["name"] != second for e in r.get("entries", [])), str(r)[:300])
    sql("DELETE FROM player_storage WHERE player_id = %s AND `key` = 7109" % second_id)
    b.request("link.unlink", {"discordUserId": DISCORD_E})


PERKS = [{"level": 1, "text": "+5% experience"}, {"level": 2, "text": "+5% catch rate"},
         {"level": 3, "text": "+10% shiny spawn rate"}]


def boost_tests(b, args):
    """Server boost perks. Returns the bridge connection still open at the end."""
    def error(r):
        return r and not r["ok"] and r["error"]["code"]

    def level(n, boosts):
        return b.request("boost.level", {"level": n, "boosts": boosts})

    def perks():
        # the reply sits in raw packet bytes, so read one JSON object and ignore whatever follows it
        text = trainer.command("/bridgetest perks", 3)
        start = text.find("bridgetest perks {")
        return json.JSONDecoder().raw_decode(text, start + len("bridgetest perks "))[0] if start >= 0 else {}

    def kill_exp():
        m = re.fullmatch(r"bridgetest killexp (\d+)", trainer.text_reply("/bridgetest killexp Rattata", "bridgetest killexp ", 2.5))
        return int(m.group(1)) if m else 0

    check("welcome lists boostPerks", "boostPerks" in b.welcome.get("features", []), str(b.welcome))
    for params, name in (({"level": 4, "boosts": 20}, "level 4"), ({"level": -1, "boosts": 0}, "level -1"),
                         ({"level": 1.5, "boosts": 3}, "a fractional level"), ({"level": "2", "boosts": 7}, "level as text"),
                         ({"level": 2, "boosts": -1}, "boosts -1"), ({"level": 2, "boosts": 1001}, "boosts 1001"),
                         ({"level": 2}, "missing boosts")):
        check("boost.level rejects " + name, error(b.request("boost.level", params)) == "invalid_params")

    account, password, character = args.listener.split(":", 2)
    trainer = Player(args, account, password, character)
    trainer.collect(1.5)

    r = level(0, 1)
    check("boost.level 0 has no perks", r and r["ok"] and r["result"] == {"level": 0, "perks": []}, str(r))
    p = perks()
    check("level 0 multiplies nothing", p.get("level") == 0 and (p.get("exp"), p.get("catch"), p.get("shiny")) == (1, 1, 1)
          and p.get("catch40") == 0.4 and p.get("shiny4096") == 4096, str(p))
    base = kill_exp()
    check("a kill gives trainer experience at level 0", base >= 20, str(base))

    trainer.collect(0.5)
    r = level(1, 3)
    check("boost.level 1 returns its perk", r and r["ok"] and r["result"] == {"level": 1, "perks": ["+5% experience"]},
          str(r))
    trainer.collect(1)
    check("level 1 is broadcast in game",
          trainer.received(b"The PokeVerse Discord reached Server Boost Level 1! Everyone now gets +5% experience."))
    p = perks()
    check("level 1: experience x1.05 only", p.get("level") == 1 and p.get("exp") == 1.05 and p.get("catch") == 1
          and p.get("shiny") == 1 and p.get("catch40") == 0.4 and p.get("shiny4096") == 4096, str(p))
    boosted = kill_exp()
    check("level 1: the same kill gives 5% more trainer experience",
          base > 0 and int(base * 1.05) - 1 <= boosted <= int(base * 1.05) + 1, "%d -> %d" % (base, boosted))

    r = level(2, 7)
    check("boost.level 2 returns two perks", r and r["ok"] and r["result"] ==
          {"level": 2, "perks": ["+5% experience", "+5% catch rate"]}, str(r))
    p = perks()
    check("level 2: experience and catch x1.05, catch 40% -> 42%", p.get("level") == 2 and p.get("exp") == 1.05
          and p.get("catch") == 1.05 and abs(p.get("catch40", 0) - 0.42) < 1e-9 and p.get("shiny4096") == 4096, str(p))
    check("level 2: a sure catch stays a sure catch and nothing goes above it",
          p.get("catch100") == 1 and p.get("catch99") == 1, str(p))
    check("level 2: the catch roll lands at about 42%", abs(p.get("catchRolled40", 0) - 0.42) < 0.005, str(p))

    r = level(3, 14)
    check("boost.level 3 returns all perks", r and r["ok"] and r["result"] ==
          {"level": 3, "perks": [x["text"] for x in PERKS]}, str(r))
    p = perks()
    check("level 3: shiny x1.1, 1 in 4096 becomes 1 in 3723", p.get("level") == 3 and p.get("shiny") == 1.1
          and p.get("shiny4096") == 3723 and p.get("exp") == 1.05 and p.get("catch") == 1.05, str(p))
    text = trainer.command("!discord perks")
    check("!discord perks lists the active perks", "PokeVerse Discord Server Boost Level 3: everyone gets +5% experience, "
          "+5% catch rate and +10% shiny spawn rate." in text, text[-300:])
    r = level(3, 15)
    trainer.collect(1)
    # the news banner's ANNOUNCEMENT JSON repeats the text twice ("f" and "x"); only the text messages count here
    said = sum(pk.count(b"reached Server Boost Level 3!") - 2 * pk.count(b'"f":"The PokeVerse Discord reached Server Boost Level 3!')
               for pk in trainer.packets)
    check("the same level again is answered but not broadcast", r and r["ok"] and r["result"]["level"] == 3
          and said == 1, str(r))

    r = level(2, 9)
    trainer.collect(1)
    check("a lower level is broadcast as a drop", trainer.received(
        b"The PokeVerse Discord dropped to Server Boost Level 2. Everyone now gets +5% experience and +5% catch rate."))

    b2 = Bridge(args.host, args.bridge_port, args.secret)
    p = perks()
    check("the level survives a bridge reconnect", p.get("level") == 2 and p.get("catch") == 1.05, str(p))
    b2.pump(1)
    trainer.close()
    return b2


def booster_disabled_tests(b):
    check("welcome has no boosterRewards when off", "boosterRewards" not in b.welcome.get("features", []), str(b.welcome))
    r = b.request("booster.rules")
    check("booster.rules is disabled when off", r and not r["ok"] and r["error"]["code"] == "disabled", str(r))
    r = b.request("booster.week", {"discordUserId": DISCORD_D, "boostSince": int(time.time()) - 2 * WEEK, "week": 1,
                                   "serverBoosts": 0})
    check("booster.week is disabled when off", r and not r["ok"] and r["error"]["code"] == "disabled", str(r))
    check("welcome has no boostPerks when off", "boostPerks" not in b.welcome.get("features", []), str(b.welcome))
    r = b.request("boost.level", {"level": 1, "boosts": 2})
    check("boost.level is disabled when off", r and not r["ok"] and r["error"]["code"] == "disabled", str(r))


def announcement_tests(b, listener, speaker, speaker_name):
    features = set(b.welcome.get("features", []))
    check("welcome lists announcements and calendar", {"announcements", "calendar"} <= features, str(b.welcome))

    now = int(time.time())
    r = b.request("calendar.range", {"from": now, "to": now + 30 * 86400})
    events = r and r.get("ok") and r["result"].get("events")
    check("calendar.range lists the next 30 days", events == {} or (isinstance(events, list) and all(
        {"key", "id", "name", "startsAt", "endsAt"} <= set(e) for e in events)), str(r)[:500])
    r = b.request("calendar.range", {"from": now, "to": now + 90 * 86400})
    check("calendar.range refuses more than 60 days", r and not r["ok"] and r["error"]["code"] == "invalid_params",
          str(r))

    r = b.request("announcements.roles", {"roles": ["Event Pings", "Senior Tutor", 5, ""], "everyone": True})
    check("announcements.roles keeps the role names", r and r["ok"] and r["result"]["roles"] == 2, str(r))
    r = b.request("announcements.roles", {"roles": "Event Pings"})
    check("announcements.roles validates params", r and not r["ok"] and r["error"]["code"] == "invalid_params", str(r))

    marker = "Bridge announcement %d" % now
    speaker.say("/b @everyone " + marker)
    e = b.wait_event(lambda ev: ev["kind"] == "announcement" and ev.get("text") == marker, 10)
    ev = e and e["event"] or {}
    check("/b sends a staff announcement with the ping", ev.get("category") == "staff" and ev.get("ping") == "everyone"
          and ev.get("author") == speaker_name and ev.get("title") == speaker_name, str(e))
    e = b.wait_event(lambda ev: ev["kind"] == "broadcast" and marker in ev.get("text", ""), 5)
    check("the old broadcast event is still sent, without the tag",
          e is not None and e["event"]["text"] == marker and e["event"]["author"] == speaker_name, str(e))
    listener.collect(1.5)
    check("the tag is taken out of the in-game text",
          listener.received(marker.encode()) and not listener.received(b"@everyone " + marker.encode()))

    marker = "Bridge role ping %d" % now
    speaker.say("/b @SeniorTutor " + marker)
    e = b.wait_event(lambda ev: ev["kind"] == "announcement" and ev.get("text") == marker, 10)
    check("/b @RoleName pings the role", e is not None and e["event"].get("ping") == "SeniorTutor", str(e))

    marker = "Bridge plain broadcast %d" % now
    speaker.say("/b " + marker)
    e = b.wait_event(lambda ev: ev["kind"] == "announcement" and ev.get("text") == marker, 10)
    check("/b without a tag pings nobody", e is not None and "ping" not in e["event"], str(e))

    # the raid's <announce> is broadcast by the engine (Game::broadcastAnnouncement)
    speaker.say("/raid Halloween Suramoon")
    listener.collect(2)
    check("a raid's announce gets the news banner", listener.received(b'"h":"Halloween raid"')
          and listener.received(b"Halloween raid: The Suramoon simulator has started!"))
    e = b.wait_event(lambda ev: ev["kind"] == "announcement" and ev.get("title") == "Halloween raid", 3)
    check("raids stay out of Discord", e is None, str(e))


def account_request(args, action, account, password, name):
    spec = importlib.util.spec_from_file_location("account_test", os.path.join(here, "account-test.py"))
    at = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(at)
    return at.request(args, action, account, password, name)


def closed_reply(bridge, timeout=3):
    """What a replaced session receives next: None once the server has closed it. Keepalive pings sent
    just before the close are skipped."""
    deadline = time.time() + timeout
    while True:
        try:
            msg = bridge.read(timeout=max(0.1, deadline - time.time()))
        except (socket.timeout, OSError):
            return "timeout"
        if msg is None or msg.get("type") != "ping" or time.time() >= deadline:
            return msg


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--login-port", type=int, default=7564)
    ap.add_argument("--bridge-port", type=int, default=7199)
    ap.add_argument("--secret", required=True)
    ap.add_argument("--catch-test", action="store_true")
    ap.add_argument("--listener", default="test:test:Trainer", help="account:password:character (ordinary trainer)")
    ap.add_argument("--speaker", default="admin:admin:Admin",
                    help="account:password:character allowed to talk in Game-Chat (level 10+ or staff)")
    ap.add_argument("--staff-character", default="Admin", help="staff character that lookups must hide")
    ap.add_argument("--link-test", action="store_true", help="player session and account linking checks")
    ap.add_argument("--linker", default="bridgelink:secret:Link Alpha:Link Beta",
                    help="account:password:first character:second character (account linking checks)")
    ap.add_argument("--code-lifetime", type=int, default=0, help="discordBridgeLinkCodeLifetime of the server")
    ap.add_argument("--booster-test", action="store_true", help="booster reward checks (feature on)")
    ap.add_argument("--booster", default="bridgebooster:secret:Booster Trainer",
                    help="account:password:character of an unlinked account (booster reward checks)")
    ap.add_argument("--giveaway-test", action="store_true", help="Discord giveaway checks (feature on)")
    ap.add_argument("--gifter", default="bridgegift:secret:Gift Trainer:Gift Second",
                    help="account:password:first character:second character of an unlinked account (giveaway checks)")
    ap.add_argument("--boost-test", action="store_true", help="server boost perk checks (feature on)")
    ap.add_argument("--booster-disabled", action="store_true",
                    help="only check that booster and boost perk requests are refused")
    ap.add_argument("--sql", default="", help="mysql command line for the database, for --booster-test")
    args = ap.parse_args()

    if args.booster_disabled:
        b = Bridge(args.host, args.bridge_port, args.secret)
        check("welcome after valid auth", b.welcome and b.welcome.get("type") == "welcome", str(b.welcome))
        booster_disabled_tests(b)
        print()
        if failures:
            print("FAIL: %d check(s) failed: %s" % (len(failures), ", ".join(failures)))
            return 1
        print("PASS: booster rewards and boost perks are off.")
        return 0

    # Authentication
    bad = Bridge(args.host, args.bridge_port, None)
    check("hello has protocol and nonce", bad.hello.get("type") == "hello" and len(bad.hello.get("nonce", "")) == 64)
    bad.send({"type": "auth", "hmac": "00" * 32})
    reply = bad.read()
    check("wrong secret is rejected", reply and reply.get("code") == "auth_failed", str(reply))
    check("connection closed after failed auth", bad.read() is None)

    b = Bridge(args.host, args.bridge_port, args.secret)
    check("welcome after valid auth", b.welcome and b.welcome.get("type") == "welcome", str(b.welcome))
    if args.link_test:
        check("welcome lists playerSessions and accountLinking features",
              {"playerSessions", "accountLinking"} <= set(b.welcome.get("features", [])), str(b.welcome))
    check("welcome lists staffChat", "staffChat" in b.welcome.get("features", []), str(b.welcome))
    boot = b.welcome["bootId"]
    b.pump(2)
    states = [e["event"]["state"] for e in b.events if e["event"]["kind"] == "server_state"]
    check("queued server_state events delivered after connect", "normal" in states, str(states))
    ids = [e["id"] for e in b.events]
    check("event ids unique and prefixed with boot id", len(ids) == len(set(ids)) and all(i.startswith(boot + "-") for i in ids))

    # Read-only requests
    r = b.request("server.status")
    check("server.status", r and r["ok"] and r["result"]["state"] == "normal" and r["result"]["uptime"] >= 0, str(r))
    r = b.request("bridge.config")
    check("bridge.config", r and r["ok"] and r["result"]["chatChannelId"] == 7 and "Mewtwo" in r["result"]["legendary"], str(r))
    r = b.request("pokemon.lookup", {"name": "pikachu"})
    res = r and r.get("result") or {}
    check("pokemon.lookup Pikachu", r and r["ok"] and res.get("found") and res.get("dexNumber") == 25
          and res.get("types") == ["Electric"], str(r)[:300])
    r = b.request("pokemon.lookup", {"name": "Mewtwo"})
    check("pokemon.lookup legendary flag", r and r["result"].get("legendary") is True, str(r)[:300])
    r = b.request("pokemon.lookup", {"name": "Not A Pokemon"})
    check("pokemon.lookup unknown", r and r["ok"] and r["result"] == {"found": False}, str(r))
    r = b.request("pokemon.search", {"query": "bulba", "limit": 5})
    check("pokemon.search", r and r["ok"] and "Bulbasaur" in r["result"]["names"], str(r))
    listener_account, listener_password, trainer = args.listener.split(":", 2)
    speaker_account, speaker_password, speaker_name = args.speaker.split(":", 2)
    r = b.request("trainer.lookup", {"name": trainer.lower()})
    check("trainer.lookup", r and r["ok"] and r["result"].get("found") and r["result"]["name"] == trainer, str(r))
    card = (r and r["ok"] and r["result"].get("card")) or {}
    check("trainer.lookup card", r["result"].get("vocation") == "Trainer" and card.get("title") == "Pokemon Trainer"
          and [b_["region"] for b_ in card.get("badges", [])] == ["Kanto", "Orange Islands", "Johto", "Hoenn", "Sinnoh", "Unova"]
          and card["badges"][0]["total"] == 8 and isinstance(card.get("trophies"), list)
          and isinstance(card.get("hidden"), list) and "since" in card, str(r)[:600])
    r = b.request("trainer.lookup", {"name": args.staff_character})
    res = (r and r["ok"] and r["result"]) or {}
    check("trainer.lookup shows staff with their group, never online",
          res.get("found") is True and isinstance(res.get("staff"), str) and res["staff"][:1].isupper()
          and res.get("online") is False, str(r))
    r = b.request("trainer.lookup", {"name": "a' OR '1'='1"})
    check("trainer.lookup rejects invalid names", r and not r["ok"] and r["error"]["code"] == "invalid_params", str(r))
    r = b.request("no.such.method")
    check("unknown method", r and not r["ok"] and r["error"]["code"] == "unknown_method", str(r))
    b.send({"type": "request", "requestId": "x", "method": "server.status", "params": "not-an-object"})
    b.sock.sendall(b"this is not json\n")
    r = b.request("server.status")
    check("bridge survives malformed input", r is not None and r["ok"], str(r))

    # Chat in both directions with real game clients
    listener = Player(args, listener_account, listener_password, trainer)
    speaker = Player(args, speaker_account, speaker_password, speaker_name)
    if args.link_test:
        e = b.wait_event(lambda ev: ev["kind"] == "player_login" and ev["character"] == trainer, 10)
        ev = e and e["event"] or {}
        check("player_login event after a successful login", e is not None and ev.get("scope") == "admin"
              and ev.get("sessionId", "").startswith(boot + "-s") and ev.get("ip") == "127.0.0.1"
              and ev.get("clientOs") == "otclient-windows" and ev.get("clientVersion") == pt.CLIENT_VERSION
              and isinstance(ev.get("accountId"), int) and ev.get("level", 0) >= 1 and ev.get("playersOnline", 0) >= 1,
              str(e))
        r = b.request("admin.sessions")
        sessions = r and r.get("ok") and r["result"]["sessions"] or []
        check("admin.sessions lists the session without IPs",
              any(x["sessionId"] == ev.get("sessionId") for x in sessions) and not any("ip" in x for x in sessions),
              str(r))
    listener.open_channel(7)
    speaker.open_channel(7)
    listener.collect(1.5)
    speaker.collect(0.5)

    marker = "bridge test %d" % int(time.time())
    speaker.say_channel(7, marker)
    e = b.wait_event(lambda ev: ev["kind"] == "chat" and ev.get("text") == marker, 10)
    check("game chat -> bridge event", e is not None and e["event"]["author"] == speaker_name and e["event"]["channelId"] == 7)
    check("Global EN stays a plain chat event", e is not None and e["event"].get("kind") == "chat"
          and e["event"].get("room") is None, str(e))

    speaker.open_channel(4)
    speaker.open_channel(2)
    speaker.collect(0.5)
    tutor_marker = "tutor room %d" % int(time.time())
    speaker.say_channel(4, tutor_marker)
    e = b.wait_event(lambda ev: ev["kind"] == "staff_chat" and ev.get("text") == tutor_marker, 10)
    check("Counselor line is staff_chat tutors", e is not None and e["event"].get("room") == "tutors"
          and e["event"].get("scope") == "admin" and e["event"].get("channelId") == 4
          and e["event"].get("author") == speaker_name, str(e))
    check("Counselor line is not a public chat event",
          not [x for x in b.events if x["event"]["kind"] == "chat" and x["event"].get("text") == tutor_marker])
    gm_marker = "gm room %d" % int(time.time())
    speaker.say_channel(2, gm_marker)
    e = b.wait_event(lambda ev: ev["kind"] == "staff_chat" and ev.get("text") == gm_marker, 10)
    check("Staff line is staff_chat gamemasters", e is not None and e["event"].get("room") == "gamemasters"
          and e["event"].get("scope") == "admin" and e["event"].get("channelId") == 2
          and e["event"].get("author") == speaker_name, str(e))

    r = b.request("chat.staff", {"room": "tutors", "author": "Pat", "text": "tutor from discord"})
    check("chat.staff tutors delivered", r and r["ok"] and r["result"]["delivered"] >= 1, str(r))
    speaker.collect(2)
    check("chat.staff tutors shown in Counselor",
          speaker.received(pt.pstr("[Discord] Pat") + struct.pack("<HBH", 0, 7, 4) + pt.pstr("tutor from discord")))
    r = b.request("chat.staff", {"room": "gamemasters", "author": "Pat", "text": "gm from discord"})
    check("chat.staff gamemasters delivered", r and r["ok"] and r["result"]["delivered"] >= 1, str(r))
    speaker.collect(2)
    check("chat.staff gamemasters shown in Staff",
          speaker.received(pt.pstr("[Discord] Pat") + struct.pack("<HBH", 0, 7, 2) + pt.pstr("gm from discord")))
    r = b.request("chat.staff", {"room": "help", "author": "Pat", "text": "nope"})
    check("chat.staff rejects a bad room", r and not r["ok"] and r["error"]["code"] == "invalid_params", str(r))

    r = b.request("chat.send", {"author": "Jim", "text": "hello from discord \u00e9 \U0001F600 @everyone"})
    check("chat.send delivered", r and r["ok"] and r["result"]["delivered"] >= 2, str(r))
    listener.collect(2)
    expected = pt.pstr("[Discord] Jim") + struct.pack("<HBH", 0, 7, 7) + pt.pstr("hello from discord \xe9 ? @everyone")
    check("discord message shown in game channel", listener.received(expected))
    b.pump(2)
    echoed = [x for x in b.events if x["event"]["kind"] == "chat" and "discord" in x["event"].get("text", "")]
    check("discord message is not echoed back (no loop)", not echoed, str(echoed))

    r = b.request("chat.send", {"author": "", "text": "x"})
    check("chat.send validates params", r and not r["ok"], str(r))

    announcement_tests(b, listener, speaker, speaker_name)

    if args.catch_test:
        before = b.request("trainer.lookup", {"name": trainer})["result"]["caught"]
        listener.say("/bridgetest miss Bulbasaur")
        listener.collect(7)
        b.pump(1)
        check("failed catch produces no catch event", not [x for x in b.events if x["event"]["kind"] == "catch"])

        listener.say("/bridgetest catch Rattata")
        listener.collect(7)
        after = b.request("trainer.lookup", {"name": trainer})["result"]["caught"]
        check("catch is registered in game data", after == before + 1, "%s -> %s" % (before, after))
        b.pump(1)
        check("a common catch produces no catch event", not [x for x in b.events if x["event"]["kind"] == "catch"])

        listener.say("/bridgetest catch Shiny Rattata")
        e = b.wait_event(lambda ev: ev["kind"] == "catch", 15)
        check("shiny catch event", e is not None and e["event"]["trainer"] == trainer
              and e["event"]["species"] == "Shiny Rattata" and e["event"]["baseSpecies"] == "Rattata"
              and e["event"]["ball"] == "ultra" and e["event"]["shiny"] is True
              and e["event"]["legendary"] is False, str(e))
        listener.collect(1)
        catches = [x for x in b.events if x["event"]["kind"] == "catch"]
        check("exactly one catch event", len(catches) == 1, str(len(catches)))

        listener.say("/bridgetest spawn Shiny Rattata")
        e = b.wait_event(lambda ev: ev["kind"] == "spawn" and ev["species"] == "Shiny Rattata"
                         and ev["source"] == "script", 10)
        check("shiny spawn event (script)", e is not None and e["event"]["shiny"] is True
              and e["event"]["source"] == "script" and e["event"]["startup"] is False, str(e))
        listener.say("/bridgetest spawn Mewtwo")
        e = b.wait_event(lambda ev: ev["kind"] == "spawn" and ev["species"] == "Mewtwo", 10)
        check("legendary spawn event", e is not None and e["event"]["legendary"] is True, str(e))
        listener.say("/bridgetest spawn Mewtwo")
        listener.collect(2)
        b.pump(1)
        check("repeated script legendary spawn is rate limited",
              len([x for x in b.events if x["event"]["kind"] == "spawn" and x["event"]["species"] == "Mewtwo"]) == 1)
        listener.say("/bridgetest spawn Rattata")
        listener.collect(2)
        b.pump(1)
        check("ordinary spawn produces no event",
              not [x for x in b.events if x["event"]["kind"] == "spawn" and x["event"]["species"] == "Rattata"])

    spawn_events = [x for x in b.events if x["event"]["kind"] == "spawn" and x["event"]["source"] == "spawn"]
    print("INFO  spawn-system shiny spawns seen: %d" % len(spawn_events))

    if args.link_test:
        link_tests(b, args, boot, listener, speaker, trainer, speaker_name)
    if args.booster_test:
        booster_tests(b, args)
    if args.giveaway_test:
        giveaway_tests(b, args)
        leaderboard_tests(b, args)

    # Reconnect: a second authenticated client replaces the first.
    listener.close()
    speaker.close()
    if args.link_test:
        ev = logout_event(b, trainer, 30)
        check("player_logout reason connection_lost when the client disappears",
              ev is not None and ev.get("reason") == "connection_lost", str(ev))
    b2 = Bridge(args.host, args.bridge_port, args.secret)
    check("reconnect accepted", b2.welcome and b2.welcome.get("bootId") == boot)
    r = b2.request("server.status")
    check("requests work after reconnect", r and r["ok"])
    old = closed_reply(b)
    check("previous session closed on reconnect", old is None, str(old))
    if args.boost_test:
        b3 = boost_tests(b2, args)
        old = closed_reply(b2)
        check("boost test reconnect replaced the session", old is None and b3.welcome.get("bootId") == boot, str(old))

    print()
    if failures:
        print("FAIL: %d check(s) failed: %s" % (len(failures), ", ".join(failures)))
        return 1
    print("PASS: Discord bridge integration checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
