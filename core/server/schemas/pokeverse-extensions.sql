-- PokeVerse database extensions (MySQL / MariaDB).
--
-- Apply after schemas/mysql.sql. These tables and columns are not part of the
-- base The Forgotten Server schema; they were reconstructed from the queries in
-- the server source (src/*.cpp) and scripts (data/**/*.lua). Column names and
-- meanings must stay compatible with those queries.
-- Every statement is idempotent so the file can be re-applied safely.

-- ---------------------------------------------------------------------------
-- Columns added to base tables
-- ---------------------------------------------------------------------------

ALTER TABLE `accounts`
  ADD COLUMN IF NOT EXISTS `lang_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `client_id` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `soulcoins` INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `referral` INT UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `referral_points` INT NOT NULL DEFAULT 0,
  -- wrong passwords in a row and the end of the lockout they cause (IOLoginData::checkPassword)
  ADD COLUMN IF NOT EXISTS `login_failures` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `login_locked_until` BIGINT NOT NULL DEFAULT 0,
  -- account email (src/accountemail.cpp): `email` is verified when `email_verified` is 1.
  -- `signup_pending` accounts were created with an email that is not verified yet; they
  -- cannot play and are deleted after 24 hours. `email_deadline` is when an older account
  -- without a verified email stops getting into the game (0: not seen since emails began).
  ADD COLUMN IF NOT EXISTS `email_verified` TINYINT(1) NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `signup_pending` TINYINT(1) NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `created_at` BIGINT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `email_deadline` BIGINT NOT NULL DEFAULT 0;

CREATE INDEX IF NOT EXISTS `email` ON `accounts` (`email`);

ALTER TABLE `players`
  ADD COLUMN IF NOT EXISTS `hidden` TINYINT(1) NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `pvparenafrags` INT UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `pvparenadeaths` INT UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `tournament_score` INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `tournament_weekly_score` INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `firstpokemon` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `lasteggtime` BIGINT NOT NULL DEFAULT 0;

-- ---------------------------------------------------------------------------
-- Account and player data
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `account_storage` (
  `account_id` INT UNSIGNED NOT NULL,
  `key` INT NOT NULL,
  `value` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`account_id`, `key`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `player_statistics` (
  `player_id` INT UNSIGNED NOT NULL,
  `key` SMALLINT UNSIGNED NOT NULL,
  `value` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`player_id`, `key`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `player_achievements` (
  `player_id` INT UNSIGNED NOT NULL,
  `key` INT NOT NULL,
  PRIMARY KEY (`player_id`, `key`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `player_highscores` (
  `player_id` INT UNSIGNED NOT NULL,
  `score_id` INT NOT NULL,
  `value` BIGINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`player_id`, `score_id`),
  KEY `score_id` (`score_id`, `value`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `player_pokemon` (
  `player_id` INT UNSIGNED NOT NULL,
  `slot` TINYINT UNSIGNED NOT NULL,
  `pokemon_number` INT NOT NULL DEFAULT 0,
  `description` TEXT NOT NULL,
  PRIMARY KEY (`player_id`, `slot`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `player_first_pokemon` (
  `id` INT UNSIGNED NOT NULL,
  `pokemon_sex` TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `player_stored_items` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `item_type` INT NOT NULL,
  `count` INT NOT NULL DEFAULT 1,
  `attributes` BLOB,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `ball_counter` (
  `player_id` INT UNSIGNED NOT NULL,
  `pokemon_id` INT NOT NULL,
  `poke` INT UNSIGNED NOT NULL DEFAULT 0,
  `great` INT UNSIGNED NOT NULL DEFAULT 0,
  `ultra` INT UNSIGNED NOT NULL DEFAULT 0,
  `safari` INT UNSIGNED NOT NULL DEFAULT 0,
  `avalanche` INT UNSIGNED NOT NULL DEFAULT 0,
  `blaze` INT UNSIGNED NOT NULL DEFAULT 0,
  `christmas` INT UNSIGNED NOT NULL DEFAULT 0,
  `coloured` INT UNSIGNED NOT NULL DEFAULT 0,
  `gaia` INT UNSIGNED NOT NULL DEFAULT 0,
  `heremit` INT UNSIGNED NOT NULL DEFAULT 0,
  `hurricane` INT UNSIGNED NOT NULL DEFAULT 0,
  `spectrum` INT UNSIGNED NOT NULL DEFAULT 0,
  `vital` INT UNSIGNED NOT NULL DEFAULT 0,
  `voltagic` INT UNSIGNED NOT NULL DEFAULT 0,
  `white easter` INT UNSIGNED NOT NULL DEFAULT 0,
  `zen` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`player_id`, `pokemon_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `egg_counter` (
  `player_id` INT UNSIGNED NOT NULL,
  `pokemon_id` INT NOT NULL,
  `tries` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`player_id`, `pokemon_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `referral_friends` (
  `account_referral` INT UNSIGNED NOT NULL,
  `account_friend` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`account_referral`, `account_friend`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `parcels` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `from_player_id` INT UNSIGNED NOT NULL,
  `to_player_id` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `coupons` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(64) NOT NULL,
  `type` TINYINT NOT NULL DEFAULT 0,
  `reward` INT NOT NULL DEFAULT 0,
  `expires` BIGINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `coupon_uses` (
  `coupon_id` INT UNSIGNED NOT NULL,
  `account_id` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`coupon_id`, `account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ---------------------------------------------------------------------------
-- World objects
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `ball_pillars` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `world_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `positionx` INT NOT NULL,
  `positiony` INT NOT NULL,
  `positionz` INT NOT NULL,
  `attributes` BLOB,
  `ball_id` INT NOT NULL,
  `creature_name` VARCHAR(255) NOT NULL,
  `creature_sex` TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `world_pos` (`world_id`, `positionx`, `positiony`, `positionz`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `berry_trees` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `world_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `positionx` INT NOT NULL,
  `positiony` INT NOT NULL,
  `positionz` INT NOT NULL,
  `itemid` INT NOT NULL,
  `growdate` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `world_pos` (`world_id`, `positionx`, `positiony`, `positionz`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ---------------------------------------------------------------------------
-- Day care
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `daycare_male` (
  `player_id` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  `ball_id` INT NOT NULL DEFAULT 0,
  `max_training_minutes` INT NOT NULL DEFAULT 0,
  `pokemon_name` VARCHAR(255) NOT NULL DEFAULT '',
  `pokemon_level` INT NOT NULL DEFAULT 0,
  `pokemon_experience` BIGINT NOT NULL DEFAULT 0,
  `pokemon_energy` INT NOT NULL DEFAULT 0,
  `pokemon_maxenergy` INT NOT NULL DEFAULT 0,
  `pokemon_nickname` VARCHAR(255) NOT NULL DEFAULT '',
  `pokemon_sex` TINYINT NOT NULL DEFAULT 0,
  `pokemon_extrapoints` INT NOT NULL DEFAULT 0,
  `pokemon_specialability` INT NOT NULL DEFAULT 0,
  `pokemon_tm1` INT NOT NULL DEFAULT 0,
  `pokemon_tm1_slot` INT NOT NULL DEFAULT 0,
  `pokemon_tm2` INT NOT NULL DEFAULT 0,
  `pokemon_tm2_slot` INT NOT NULL DEFAULT 0,
  `ball_seal` INT NOT NULL DEFAULT 0,
  `attributes` BLOB,
  PRIMARY KEY (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `daycare_female` LIKE `daycare_male`;

CREATE TABLE IF NOT EXISTS `daycare_plates` (
  `player_id` INT UNSIGNED NOT NULL,
  `item_id` INT NOT NULL,
  PRIMARY KEY (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ---------------------------------------------------------------------------
-- Markets and traders
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `market_offers` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `sale` TINYINT(1) NOT NULL DEFAULT 0,
  `itemtype` INT UNSIGNED NOT NULL,
  `amount` SMALLINT UNSIGNED NOT NULL,
  `created` BIGINT UNSIGNED NOT NULL,
  `anonymous` TINYINT(1) NOT NULL DEFAULT 0,
  `price` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `sale` (`sale`, `itemtype`),
  KEY `created` (`created`),
  KEY `player_id` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `market_history` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `sale` TINYINT(1) NOT NULL DEFAULT 0,
  `itemtype` INT UNSIGNED NOT NULL,
  `amount` SMALLINT UNSIGNED NOT NULL,
  `price` INT UNSIGNED NOT NULL DEFAULT 0,
  `expires_at` BIGINT UNSIGNED NOT NULL,
  `inserted` BIGINT UNSIGNED NOT NULL,
  `state` TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`, `sale`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Global Trade Station (data/lib/ps/systems/066-gts.lua). kind 0 is an item offer (sale 1 sells
-- items held here, sale 0 buys with money held here), kind 1 a Pokemon for sale: itemtype is then
-- the ball and attributes the ball itself. price is per piece.
CREATE TABLE IF NOT EXISTS `gts_offers` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `kind` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `sale` TINYINT(1) NOT NULL DEFAULT 1,
  `itemtype` INT UNSIGNED NOT NULL,
  `amount` INT UNSIGNED NOT NULL DEFAULT 1,
  `price` BIGINT UNSIGNED NOT NULL,
  `created` BIGINT NOT NULL,
  `expires` BIGINT NOT NULL,
  `pokemon_name` VARCHAR(255) NOT NULL DEFAULT '',
  `pokemon_level` INT NOT NULL DEFAULT 0,
  `attributes` BLOB,
  PRIMARY KEY (`id`),
  KEY `item` (`kind`, `itemtype`, `expires`),
  KEY `pokemon` (`kind`, `pokemon_name`, `expires`),
  KEY `player_id` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- state 1 done (sold or bought), 2 cancelled, 3 expired
CREATE TABLE IF NOT EXISTS `gts_history` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `kind` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `sale` TINYINT(1) NOT NULL DEFAULT 1,
  `itemtype` INT UNSIGNED NOT NULL,
  `pokemon_name` VARCHAR(255) NOT NULL DEFAULT '',
  `pokemon_level` INT NOT NULL DEFAULT 0,
  `amount` INT UNSIGNED NOT NULL DEFAULT 1,
  `price` BIGINT UNSIGNED NOT NULL,
  `state` TINYINT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`, `date`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `pokemon_market` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  `pokemon_name` VARCHAR(255) NOT NULL,
  `pokemon_level` INT NOT NULL DEFAULT 0,
  `pokemon_extrapoints` INT NOT NULL DEFAULT 0,
  `pokemon_sex` TINYINT NOT NULL DEFAULT 0,
  `pokemon_specialability` INT NOT NULL DEFAULT 0,
  `pokemon_eggmove` VARCHAR(255) NOT NULL DEFAULT '',
  `ball_id` INT NOT NULL DEFAULT 0,
  `attributes` BLOB,
  `value` BIGINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`),
  KEY `pokemon_name` (`pokemon_name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `poketrader_offerts` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `item_id` INT NOT NULL,
  `count` INT NOT NULL DEFAULT 1,
  `min_bid` BIGINT NOT NULL DEFAULT 0,
  `created` BIGINT NOT NULL,
  `deadline` BIGINT NOT NULL,
  `world_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `world_id` (`world_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `poketrader_bids` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `offert_id` INT UNSIGNED NOT NULL,
  `created` BIGINT NOT NULL,
  `bid` BIGINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `offert_id` (`offert_id`),
  KEY `player_id` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- the most the trainer would pay (held when it is set); `bid` is the price they pay now (PokeTrader)
ALTER TABLE `poketrader_bids`
  ADD COLUMN IF NOT EXISTS `max_bid` BIGINT NOT NULL DEFAULT 0;
UPDATE `poketrader_bids` SET `max_bid` = `bid` WHERE `max_bid` < `bid`;

-- each new price or leader of a lot this week, for the bid log in the auction window
CREATE TABLE IF NOT EXISTS `poketrader_bid_log` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `offert_id` INT UNSIGNED NOT NULL,
  `player_id` INT UNSIGNED NOT NULL,
  `price` BIGINT NOT NULL,
  `auto` TINYINT NOT NULL DEFAULT 0,
  `created` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `offert_id` (`offert_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ---------------------------------------------------------------------------
-- Elite Four
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `elite_four_champions` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  `lookbody` INT NOT NULL DEFAULT 0,
  `lookfeet` INT NOT NULL DEFAULT 0,
  `lookhead` INT NOT NULL DEFAULT 0,
  `looklegs` INT NOT NULL DEFAULT 0,
  `looktype` INT NOT NULL DEFAULT 0,
  `lookaddons` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `date` (`date`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `elite_four_champion_pokemons` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `level` INT NOT NULL DEFAULT 0,
  `nickname` VARCHAR(255) NOT NULL DEFAULT '',
  `sex` TINYINT NOT NULL DEFAULT 0,
  `extra_points` INT NOT NULL DEFAULT 0,
  `special_ability` INT NOT NULL DEFAULT 0,
  `moveset` TEXT,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ---------------------------------------------------------------------------
-- Tournaments
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `tournaments` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tournament_id` INT NOT NULL,
  `world_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `name` VARCHAR(255) NOT NULL DEFAULT '',
  `min_level` INT NOT NULL DEFAULT 0,
  `max_level` INT NOT NULL DEFAULT 0,
  `last_winner` INT UNSIGNED NOT NULL DEFAULT 0,
  `last_date` BIGINT NOT NULL DEFAULT 0,
  `number` INT NOT NULL DEFAULT 0,
  `next_date` BIGINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tournament_world` (`tournament_id`, `world_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `tournament_inscriptions` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tournament_id` INT NOT NULL,
  `player_id` INT UNSIGNED NOT NULL,
  `account_id` INT UNSIGNED NOT NULL,
  `world_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `tournament_world` (`tournament_id`, `world_id`),
  KEY `player_id` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `tournament_bans` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `expires` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `tournament_histories` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tournament_id` INT NOT NULL,
  `winner` INT UNSIGNED NOT NULL,
  `loser` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  `round` INT NOT NULL DEFAULT 0,
  `show` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `winner_loser` (`winner`, `loser`),
  KEY `tournament_id` (`tournament_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `tournament_history_pokemon` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tournament_history_id` INT UNSIGNED NOT NULL,
  `player_id` INT UNSIGNED NOT NULL,
  `pokemon_number` INT NOT NULL DEFAULT 0,
  `description` TEXT,
  PRIMARY KEY (`id`),
  KEY `tournament_history_id` (`tournament_history_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `tournament_winners` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tournament_id` INT NOT NULL,
  `winner` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `tournament_weekly_winners` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `date` (`date`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ---------------------------------------------------------------------------
-- Polls
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `polls` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(255) NOT NULL,
  `question` TEXT NOT NULL,
  `deadline` DATETIME NOT NULL,
  `text_mode` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `poll_options` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `poll_id` INT UNSIGNED NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `poll_id` (`poll_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `poll_votes` (
  `poll_id` INT UNSIGNED NOT NULL,
  `account_id` INT UNSIGNED NOT NULL,
  `poll_option_id` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`poll_id`, `account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `poll_texts` (
  `poll_id` INT UNSIGNED NOT NULL,
  `account_id` INT UNSIGNED NOT NULL,
  `text` TEXT NOT NULL,
  PRIMARY KEY (`poll_id`, `account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ---------------------------------------------------------------------------
-- Data logs (write-mostly audit tables; `date` is a Unix timestamp)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `datalog_bank_transactions` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `action_id` INT NOT NULL,
  `sender` INT UNSIGNED NOT NULL DEFAULT 0,
  `receiver` INT UNSIGNED NOT NULL DEFAULT 0,
  `amount` BIGINT NOT NULL DEFAULT 0,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sender` (`sender`),
  KEY `receiver` (`receiver`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_boss_rewards` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `item_id` INT NOT NULL,
  `count` INT NOT NULL DEFAULT 1,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_anniversary_drops` LIKE `datalog_boss_rewards`;
CREATE TABLE IF NOT EXISTS `datalog_christmas_drops` LIKE `datalog_boss_rewards`;
CREATE TABLE IF NOT EXISTS `datalog_easter_drops` LIKE `datalog_boss_rewards`;
CREATE TABLE IF NOT EXISTS `datalog_halloween_drops` LIKE `datalog_boss_rewards`;
CREATE TABLE IF NOT EXISTS `datalog_julyvacation_drops` LIKE `datalog_boss_rewards`;
CREATE TABLE IF NOT EXISTS `datalog_surprise_box` LIKE `datalog_boss_rewards`;
CREATE TABLE IF NOT EXISTS `datalog_rangerclub_boss_rewards` LIKE `datalog_boss_rewards`;

CREATE TABLE IF NOT EXISTS `datalog_boss_spawns` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `world_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `name` VARCHAR(255) NOT NULL,
  `posx` INT NOT NULL,
  `posy` INT NOT NULL,
  `posz` INT NOT NULL,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_casino_token_bought` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `date` BIGINT NOT NULL,
  `player_id` INT UNSIGNED NOT NULL,
  `item_id` INT NOT NULL,
  `count` INT NOT NULL DEFAULT 1,
  `tokens` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_mastery_token_bought` LIKE `datalog_casino_token_bought`;

CREATE TABLE IF NOT EXISTS `datalog_caughts` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `pokemon_number` INT NOT NULL,
  `tries` INT NOT NULL DEFAULT 0,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_coin_uses` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `date` BIGINT NOT NULL,
  `player_id` INT UNSIGNED NOT NULL,
  `use` INT NOT NULL,
  `amount` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_token_bought` LIKE `datalog_coin_uses`;

CREATE TABLE IF NOT EXISTS `datalog_colosseum_arena` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `date` BIGINT NOT NULL,
  `account_id` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  KEY `account_id` (`account_id`, `date`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_duel_bet` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `leader_a` INT UNSIGNED NOT NULL,
  `leader_b` INT UNSIGNED NOT NULL,
  `player_id` INT UNSIGNED NOT NULL,
  `amount` BIGINT NOT NULL DEFAULT 0,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_egg_generate` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `egg` VARCHAR(255) NOT NULL,
  `date` BIGINT NOT NULL,
  `tries` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_egg_move_generate` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `date` BIGINT NOT NULL,
  `player_id` INT UNSIGNED NOT NULL,
  `pokemon_name` VARCHAR(255) NOT NULL,
  `pokemon_level` INT NOT NULL DEFAULT 0,
  `pokemon_extrapoints` INT NOT NULL DEFAULT 0,
  `egg_move` VARCHAR(255) NOT NULL,
  `from_egg` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_egg_move_regenerate` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `date` BIGINT NOT NULL,
  `player_id` INT UNSIGNED NOT NULL,
  `pokemon_name` VARCHAR(255) NOT NULL,
  `pokemon_level` INT NOT NULL DEFAULT 0,
  `pokemon_extrapoints` INT NOT NULL DEFAULT 0,
  `egg_move` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_logins` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  `ip` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_map_items` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `itemtype` INT NOT NULL,
  `count` INT NOT NULL DEFAULT 1,
  `attributes` BLOB,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_online` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `world_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `date` BIGINT NOT NULL,
  `online` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_ping` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  `ping` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- One row per logout; the next login fills the row whose on_login_count is still NULL.
CREATE TABLE IF NOT EXISTS `datalog_player_items` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `on_login_count` INT NULL DEFAULT NULL,
  `on_login_date` BIGINT NULL DEFAULT NULL,
  `on_logout_count` INT NOT NULL DEFAULT 0,
  `on_logout_date` BIGINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Databases created before the table had an `id` column allowed only one row per player,
-- so every logout after the first one failed with a duplicate key.
SET @pv_sql := IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE()
    AND table_name = 'datalog_player_items' AND column_name = 'id') = 0,
  'ALTER TABLE `datalog_player_items` DROP PRIMARY KEY,
     ADD COLUMN `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST,
     ADD KEY `player_id` (`player_id`),
     MODIFY `on_login_count` INT NULL DEFAULT NULL,
     MODIFY `on_login_date` BIGINT NULL DEFAULT NULL',
  'DO 0');
PREPARE pv_stmt FROM @pv_sql;
EXECUTE pv_stmt;
DEALLOCATE PREPARE pv_stmt;

CREATE TABLE IF NOT EXISTS `datalog_player_ups` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `from_level` INT NOT NULL,
  `to_level` INT NOT NULL,
  `date` BIGINT NOT NULL,
  `posx` INT NOT NULL DEFAULT 0,
  `posy` INT NOT NULL DEFAULT 0,
  `posz` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_pokemon_ups` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `pokemon_number` INT NOT NULL,
  `from_level` INT NOT NULL,
  `to_level` INT NOT NULL,
  `date` BIGINT NOT NULL,
  `posx` INT NOT NULL DEFAULT 0,
  `posy` INT NOT NULL DEFAULT 0,
  `posz` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_poke_nick_change` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `old_nickname` VARCHAR(255) NOT NULL DEFAULT '',
  `new_nickname` VARCHAR(255) NOT NULL DEFAULT '',
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_pokemon_market` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `seller` INT UNSIGNED NOT NULL,
  `buyer` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  `ball_id` INT NOT NULL DEFAULT 0,
  `attributes` BLOB,
  `value` BIGINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_poketrader_boughts` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `item_id` INT NOT NULL,
  `count` INT NOT NULL DEFAULT 1,
  `bid` BIGINT NOT NULL DEFAULT 0,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_rangerclub_boss` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `boss_id` INT NOT NULL,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_rangerclub_task` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `task_id` INT NOT NULL,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_referral_exchange` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `date` BIGINT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `datalog_slot_machine` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `date` BIGINT NOT NULL,
  `player_id` INT UNSIGNED NOT NULL,
  `gain` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ---------------------------------------------------------------------------
-- Discord account links (PokeVerse-Discord bot, docs/discord-bridge.md)
-- ---------------------------------------------------------------------------
-- One row per linked game account; the game server is the only writer. The Discord user ID
-- is a snowflake stored as text so it never loses precision. `main_player_id` is the
-- character used as the Discord nickname; NULL means "not chosen", and the bridge then uses
-- the account's first-created character (lowest `players`.`id`).
-- Rollback: DROP TABLE `discord_account_links`; no other table refers to it and no existing
-- table was changed.
CREATE TABLE IF NOT EXISTS `discord_account_links` (
  `account_id` INT NOT NULL,
  `discord_user_id` VARCHAR(20) NOT NULL,
  `main_player_id` INT NULL DEFAULT NULL,
  `linked_at` BIGINT UNSIGNED NOT NULL,
  `updated_at` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`account_id`),
  UNIQUE KEY `discord_user_id` (`discord_user_id`),
  KEY `main_player_id` (`main_player_id`),
  CONSTRAINT `discord_account_links_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `discord_account_links_main` FOREIGN KEY (`main_player_id`) REFERENCES `players` (`id`) ON DELETE SET NULL
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- Discord booster rewards (087-discordBoosters.lua, docs/discord-bridge.md)
-- ---------------------------------------------------------------------------
-- The ledger of paid boost weeks: one row per Discord user, streak (`boost_since`, the unix
-- time Discord reports as "boosting since") and week. The unique key is what stops a week
-- from being paid twice; the row and the `accounts`.`soulcoins` deposit are written in one
-- transaction (src/discordbridge.cpp). The amounts are the ones paid, from the config.
-- `community` is the community bonus paid on loyalty weeks and `server_boosts` the server's
-- boost count the bot reported for that week (the bonus is capped by the config, not by it).
-- Rollback: DROP TABLE `discord_booster_rewards`; no other table refers to it and no existing
-- table was changed. Soul Coins already deposited stay on the accounts. To undo only the
-- community columns: ALTER TABLE `discord_booster_rewards` DROP COLUMN `community`,
-- DROP COLUMN `server_boosts`.
CREATE TABLE IF NOT EXISTS `discord_booster_rewards` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `discord_user_id` VARCHAR(20) NOT NULL,
  `account_id` INT NOT NULL,
  `boost_since` BIGINT UNSIGNED NOT NULL,
  `week` INT NOT NULL,
  `weekly` INT NOT NULL DEFAULT 0,
  `loyalty` INT NOT NULL DEFAULT 0,
  `yearly` INT NOT NULL DEFAULT 0,
  `community` INT NOT NULL DEFAULT 0,
  `server_boosts` INT NOT NULL DEFAULT 0,
  `total` INT NOT NULL DEFAULT 0,
  `created_at` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `discord_booster_week` (`discord_user_id`, `boost_since`, `week`),
  KEY `discord_user_id` (`discord_user_id`),
  KEY `account_id` (`account_id`),
  CONSTRAINT `discord_booster_rewards_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
) ENGINE = InnoDB;

-- Ledgers created before the community bonus.
ALTER TABLE `discord_booster_rewards`
  ADD COLUMN IF NOT EXISTS `community` INT NOT NULL DEFAULT 0 AFTER `yearly`,
  ADD COLUMN IF NOT EXISTS `server_boosts` INT NOT NULL DEFAULT 0 AFTER `community`;

-- ---------------------------------------------------------------------------
-- Discord giveaways (110-discordGiveaways.lua, docs/discord-bridge.md)
-- ---------------------------------------------------------------------------
-- One row per prize won: per giveaway (the bot's id) and Discord user, and per giveaway and game
-- account, so a retried award never pays twice and one account wins once per giveaway. Verse Orbs
-- are `paid` on the account at once; items are `delivered` to `player_id`'s PC inbox, or `pending`
-- until the winner claims them (/claim in Discord, !claim in game). `amount` is what is still
-- waiting while pending.
-- Rollback: DROP TABLE `discord_giveaway_prizes`; no other table refers to it and no existing table
-- was changed. Verse Orbs and items already given stay with the players.
CREATE TABLE IF NOT EXISTS `discord_giveaway_prizes` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `giveaway_id` VARCHAR(64) NOT NULL,
  `discord_user_id` VARCHAR(20) NOT NULL,
  `account_id` INT NOT NULL,
  `title` VARCHAR(100) NOT NULL DEFAULT '',
  `kind` VARCHAR(8) NOT NULL,
  `itemtype` INT NOT NULL DEFAULT 0,
  `amount` INT NOT NULL,
  `status` VARCHAR(10) NOT NULL,
  `player_id` INT NULL DEFAULT NULL,
  `created_at` BIGINT UNSIGNED NOT NULL,
  `delivered_at` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `giveaway_user` (`giveaway_id`, `discord_user_id`),
  UNIQUE KEY `giveaway_account` (`giveaway_id`, `account_id`),
  KEY `account_status` (`account_id`, `status`),
  CONSTRAINT `discord_giveaway_prizes_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- Discord leaderboards (111-discordLeaderboards.lua, docs/discord-bridge.md)
-- ---------------------------------------------------------------------------
-- The weekly boards' counts: per week (Monday 00:00 server time, unix seconds), counter
-- (catches, shiny, quests) and character. updated_at breaks ties: who got there first.
-- Rollback: DROP TABLE `discord_leaderboard_weekly`, `discord_leaderboard_winners`; nothing refers
-- to them. Prizes already paid stay with the players (the giveaway ledger keeps them).
CREATE TABLE IF NOT EXISTS `discord_leaderboard_weekly` (
  `week` BIGINT UNSIGNED NOT NULL,
  `board` VARCHAR(16) NOT NULL,
  `player_id` INT NOT NULL,
  `value` INT NOT NULL DEFAULT 0,
  `updated_at` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`week`, `board`, `player_id`),
  KEY `ranking` (`week`, `board`, `value`),
  CONSTRAINT `discord_leaderboard_weekly_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE = InnoDB;

-- A finished week's prize winners per weekly board, fixed the first time the week is paid.
CREATE TABLE IF NOT EXISTS `discord_leaderboard_winners` (
  `week` BIGINT UNSIGNED NOT NULL,
  `board` VARCHAR(16) NOT NULL,
  `place` TINYINT UNSIGNED NOT NULL,
  `player_id` INT NOT NULL,
  `account_id` INT NOT NULL,
  `discord_user_id` VARCHAR(20) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `value` INT NOT NULL,
  PRIMARY KEY (`week`, `board`, `place`)
) ENGINE = InnoDB;

-- Days played (giveaway entry rule) counts an account's logins; this keeps that quick.
CREATE INDEX IF NOT EXISTS `player_id` ON `datalog_logins` (`player_id`);

-- ---------------------------------------------------------------------------
-- Account emails and security log (src/accountemail.cpp)
-- ---------------------------------------------------------------------------
-- One live code per account and purpose (1 verify `email`, 2 password reset, 3 email change:
-- the code sent to the old email, `email` the new one). Only a SHA-256 of the code is kept;
-- it expires after 15 minutes or 5 wrong tries.
-- Rollback: DROP TABLE `account_codes`, `account_security_log`; the account columns above
-- can stay.
CREATE TABLE IF NOT EXISTS `account_codes` (
  `account_id` INT NOT NULL,
  `purpose` TINYINT UNSIGNED NOT NULL,
  `code_hash` CHAR(64) NOT NULL,
  `email` VARCHAR(255) NOT NULL DEFAULT '',
  `created_at` BIGINT NOT NULL,
  `expires_at` BIGINT NOT NULL,
  `tries` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`account_id`, `purpose`),
  KEY `email` (`email`),
  CONSTRAINT `account_codes_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
) ENGINE = InnoDB;

-- Logins, wrong passwords, lockouts and account changes, kept for 180 days.
CREATE TABLE IF NOT EXISTS `account_security_log` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `account_id` INT NOT NULL,
  `time` BIGINT NOT NULL,
  `ip` INT UNSIGNED NOT NULL DEFAULT 0,
  `event` VARCHAR(32) NOT NULL,
  `detail` VARCHAR(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  KEY `account_time` (`account_id`, `time`),
  KEY `time` (`time`),
  CONSTRAINT `account_security_log_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- Daily tasks (data/lib/ps/systems/062-dailyTasks.lua)
-- ---------------------------------------------------------------------------
-- One row per character: `day` is the server-local date the tasks were picked for and
-- `data` the JSON state (tasks, progress, claims, reroll). Only the game server writes it.
-- Rollback: DROP TABLE `player_daily_tasks`; no existing table was changed.
CREATE TABLE IF NOT EXISTS `player_daily_tasks` (
  `player_id` INT NOT NULL,
  `day` CHAR(10) NOT NULL,
  `data` TEXT NOT NULL,
  `updated_at` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`player_id`),
  CONSTRAINT `player_daily_tasks_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- Weekly tasks and the hunting board (data/lib/ps/systems/062-dailyTasks.lua, 064-huntingTasks.lua)
-- ---------------------------------------------------------------------------
-- One row per character and board ("weekly", "hunting"): `period` is the Monday the weekly
-- tasks were picked for (empty for the hunting board) and `data` the JSON state. Only the
-- game server writes it.
-- Rollback: DROP TABLE `player_task_boards`; no existing table was changed.
CREATE TABLE IF NOT EXISTS `player_task_boards` (
  `player_id` INT NOT NULL,
  `board` VARCHAR(16) NOT NULL,
  `period` VARCHAR(16) NOT NULL,
  `data` TEXT NOT NULL,
  `updated_at` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`player_id`, `board`),
  CONSTRAINT `player_task_boards_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- One-time data migrations
-- ---------------------------------------------------------------------------
-- Each migration runs once per database and is recorded here by name.
CREATE TABLE IF NOT EXISTS `pokeverse_migrations` (
  `name` VARCHAR(64) NOT NULL,
  `applied_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`name`)
) ENGINE = InnoDB;

-- New characters start duel win/loss and battle win/loss at 0 (they are counters), and the
-- trainer skills headbutting (4), catching (5) and fishing (6) at 1.
DROP TRIGGER IF EXISTS `oncreate_players`;
CREATE TRIGGER `oncreate_players` AFTER INSERT ON `players` FOR EACH ROW
  INSERT INTO `player_skills` (`player_id`, `skillid`, `value`) VALUES
    (NEW.`id`, 0, 0), (NEW.`id`, 1, 0), (NEW.`id`, 2, 0), (NEW.`id`, 3, 0),
    (NEW.`id`, 4, 1), (NEW.`id`, 5, 1), (NEW.`id`, 6, 1);

-- Databases from before the counters started at 0 lose the 10 their characters started with;
-- levels earned above it stay.
UPDATE `player_skills` SET `value` = GREATEST(`value` - 10, 0), `count` = 0
  WHERE `skillid` IN (0, 1, 2, 3, 4, 6)
    AND NOT EXISTS (SELECT 1 FROM `pokeverse_migrations` WHERE `name` = 'skills-start-at-0');
INSERT IGNORE INTO `pokeverse_migrations` (`name`) VALUES ('skills-start-at-0');

-- Characters still at trainer skill 0 move up to 1; nobody loses a level.
UPDATE `player_skills` SET `value` = 1, `count` = 0
  WHERE `skillid` IN (4, 5, 6) AND `value` < 1
    AND NOT EXISTS (SELECT 1 FROM `pokeverse_migrations` WHERE `name` = 'trainer-skills-start-at-1');
INSERT IGNORE INTO `pokeverse_migrations` (`name`) VALUES ('trainer-skills-start-at-1');

-- The Pokemon market and item market NPCs were retired for the GTS. Their listings move over
-- with a fresh 7 days; item offers the GTS doesn't trade come back to their trainers at login.
START TRANSACTION;
INSERT INTO `gts_offers` (`player_id`, `kind`, `sale`, `itemtype`, `amount`, `price`, `created`, `expires`,
    `pokemon_name`, `pokemon_level`, `attributes`)
  SELECT `player_id`, 1, 1, `ball_id`, 1, `value`, `date`, UNIX_TIMESTAMP() + 604800,
    `pokemon_name`, `pokemon_level`, `attributes`
  FROM `pokemon_market`;
DELETE FROM `pokemon_market`;
INSERT INTO `gts_offers` (`player_id`, `kind`, `sale`, `itemtype`, `amount`, `price`, `created`, `expires`)
  SELECT `player_id`, 0, `sale`, `itemtype`, `amount`, `price`, `created`, UNIX_TIMESTAMP() + 604800
  FROM `market_offers`;
DELETE FROM `market_offers`;
COMMIT;

-- PC (lib/ps/systems/067-pc.lua). A Pokemon in a Poke box keeps its ball's attributes, like the GTS;
-- box 0 slot 0 is where a Pokemon waits while two swap places.
CREATE TABLE IF NOT EXISTS `pc_boxes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `box` TINYINT UNSIGNED NOT NULL,
  `slot` TINYINT UNSIGNED NOT NULL,
  `ball_id` INT UNSIGNED NOT NULL,
  `pokemon_name` VARCHAR(255) NOT NULL DEFAULT '',
  `pokemon_level` INT NOT NULL DEFAULT 0,
  `attributes` BLOB,
  `created` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `place` (`player_id`, `box`, `slot`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `pc_box_names` (
  `player_id` INT UNSIGNED NOT NULL,
  `box` TINYINT UNSIGNED NOT NULL,
  `name` VARCHAR(20) NOT NULL,
  PRIMARY KEY (`player_id`, `box`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `pc_stash` (
  `player_id` INT UNSIGNED NOT NULL,
  `itemtype` INT UNSIGNED NOT NULL,
  `count` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`player_id`, `itemtype`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `pc_inbox` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT UNSIGNED NOT NULL,
  `itemtype` INT UNSIGNED NOT NULL,
  `count` INT UNSIGNED NOT NULL DEFAULT 1,
  `pokemon_name` VARCHAR(255) NOT NULL DEFAULT '',
  `pokemon_level` INT NOT NULL DEFAULT 0,
  `attributes` BLOB,
  `source` VARCHAR(64) NOT NULL DEFAULT '',
  `created` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `player_id` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Pokepedia (lib/ps/systems/069-pokepedia.lua): items a trainer has discovered (shop items are
-- known without a row), and defeats and catches per species for the Pokedex knowledge levels.
-- Rollback: DROP TABLE `player_item_discoveries`, `player_dex_kills`; no existing table was changed.
CREATE TABLE IF NOT EXISTS `player_item_discoveries` (
  `player_id` INT NOT NULL,
  `itemtype` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`player_id`, `itemtype`),
  CONSTRAINT `player_item_discoveries_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `player_dex_kills` (
  `player_id` INT NOT NULL,
  `species` VARCHAR(40) NOT NULL,
  `kills` INT UNSIGNED NOT NULL DEFAULT 0,
  `catches` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`player_id`, `species`),
  CONSTRAINT `player_dex_kills_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Event calendar (lib/ps/systems/077-eventCalendar.lua): the events staff add with /calendar. The
-- holidays are rules in the code and have no rows. rule is once, yearly (starts_at's date and time
-- every year), weekend or nthweekend (nth: 1-5, -1 = the last); bonuses is like "exp=2,shiny=1.5".
-- Rollback: DROP TABLE `event_calendar`; no existing table was changed.
CREATE TABLE IF NOT EXISTS `event_calendar` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `world_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `name` VARCHAR(40) NOT NULL,
  `rule` VARCHAR(16) NOT NULL,
  `starts_at` INT NOT NULL DEFAULT 0,
  `length` INT NOT NULL DEFAULT 0,
  `nth` TINYINT NOT NULL DEFAULT 0,
  `bonuses` VARCHAR(255) NOT NULL,
  `created_by` VARCHAR(255) NOT NULL DEFAULT '',
  `created_at` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Decorations (lib/ps/systems/080-decorations.lua): props staff place by hand with /deco or the
-- Admin window. set_id is a decoration set ("christmas", "autumn"...); the prop goes up on its tile
-- while that set is up. The automatic props around the temples have no rows.
-- Rollback: DROP TABLE `decoration_spots`; no existing table was changed.
CREATE TABLE IF NOT EXISTS `decoration_spots` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `world_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `set_id` VARCHAR(32) NOT NULL,
  `x` SMALLINT UNSIGNED NOT NULL,
  `y` SMALLINT UNSIGNED NOT NULL,
  `z` TINYINT UNSIGNED NOT NULL,
  `itemid` SMALLINT UNSIGNED NOT NULL,
  `added_by` VARCHAR(255) NOT NULL DEFAULT '',
  `added_at` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `decoration_spots_tile` (`world_id`, `set_id`, `x`, `y`, `z`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Reports (lib/ps/systems/083-reports.lua): bug reports and player reports sent from the in-game
-- Reports window. Staff read and answer them in the same window; the Discord bridge posts each one
-- in a forum (docs/reports.md). `client` is what the reporter's client said about itself (system,
-- version, renderer, window size); never an IP address.
-- Rollback: DROP TABLE `report_screenshots`; DROP TABLE `report_events`; DROP TABLE `reports`; no existing
-- table was changed.
CREATE TABLE IF NOT EXISTS `reports` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `world_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `kind` VARCHAR(8) NOT NULL,
  `category` VARCHAR(24) NOT NULL,
  `status` VARCHAR(16) NOT NULL DEFAULT 'open',
  `title` VARCHAR(80) NOT NULL,
  `description` TEXT NOT NULL,
  `account_id` INT NOT NULL,
  `player_id` INT NOT NULL,
  `player_name` VARCHAR(255) NOT NULL,
  `player_level` INT NOT NULL DEFAULT 0,
  `target_id` INT NOT NULL DEFAULT 0,
  `target_name` VARCHAR(255) NOT NULL DEFAULT '',
  `statement` VARCHAR(255) NOT NULL DEFAULT '',
  `posx` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `posy` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `posz` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `area` VARCHAR(64) NOT NULL DEFAULT '',
  `pokemon` VARCHAR(64) NOT NULL DEFAULT '',
  `client` VARCHAR(255) NOT NULL DEFAULT '',
  `context` TEXT NOT NULL,
  `staff_note` TEXT NOT NULL,
  `handled_by` VARCHAR(255) NOT NULL DEFAULT '',
  `assigned_to` VARCHAR(255) NOT NULL DEFAULT '',
  `duplicate_of` INT UNSIGNED NOT NULL DEFAULT 0,
  `reporter_seen` TINYINT NOT NULL DEFAULT 1,
  `created_at` INT NOT NULL DEFAULT 0,
  `updated_at` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `reports_status` (`world_id`, `kind`, `status`),
  KEY `reports_account` (`account_id`),
  KEY `reports_duplicate` (`duplicate_of`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Every status change and staff note on a report, oldest first. `source` is game or discord.
CREATE TABLE IF NOT EXISTS `report_events` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `report_id` INT UNSIGNED NOT NULL,
  `at` INT NOT NULL DEFAULT 0,
  `author` VARCHAR(255) NOT NULL DEFAULT '',
  `source` VARCHAR(8) NOT NULL DEFAULT 'game',
  `status` VARCHAR(16) NOT NULL DEFAULT '',
  `note` TEXT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `report_events_report` (`report_id`),
  FOREIGN KEY (`report_id`) REFERENCES `reports` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- The screenshot sent with a report: a PNG as base64 text, received in parts from the client. The bot
-- reads it in slices for the Discord post, and staff can view it in the Reports window.
CREATE TABLE IF NOT EXISTS `report_screenshots` (
  `report_id` INT UNSIGNED NOT NULL,
  `parts` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `received` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `done` TINYINT NOT NULL DEFAULT 0,
  `data` MEDIUMTEXT NOT NULL,
  PRIMARY KEY (`report_id`),
  FOREIGN KEY (`report_id`) REFERENCES `reports` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- What the account's Soul Coins went on in the Store, and its withdraws and deposits (Store.sendHistory).
-- amount is negative for coins spent or withdrawn.
CREATE TABLE IF NOT EXISTS `store_history` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `account_id` INT UNSIGNED NOT NULL,
  `player_id` INT UNSIGNED NOT NULL,
  `date` BIGINT NOT NULL,
  `amount` INT NOT NULL,
  `description` VARCHAR(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  KEY `store_history_account` (`account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- ---------------------------------------------------------------------------
-- Buying Verse Orbs with PayPal (core/payments/payments.py, 101-payments.lua, docs/payments.md)
-- ---------------------------------------------------------------------------
-- Verse Orbs are the player-facing name of Soul Coins: bought orbs go onto `accounts`.`soulcoins`.
-- Rollback: DROP TABLE `payment_notices`, `payment_events`, `payment_orders`, `payment_links`; no
-- existing table was changed and orbs already credited stay on the accounts.

-- The link the Store's Buy Verse Orbs button opens: a random token for the account, made by the game
-- server and read by the payment service. It only lets someone pay for orbs on that account, and
-- expires after 30 minutes.
CREATE TABLE IF NOT EXISTS `payment_links` (
  `token` CHAR(32) NOT NULL,
  `account_id` INT NOT NULL,
  `player_id` INT NOT NULL,
  `created_at` BIGINT NOT NULL,
  `expires_at` BIGINT NOT NULL,
  PRIMARY KEY (`token`),
  KEY `payment_links_account` (`account_id`),
  KEY `payment_links_expires` (`expires_at`),
  CONSTRAINT `payment_links_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE
) ENGINE = InnoDB;

-- One row per PayPal order. `status`: created, pending (PayPal is still clearing the payment),
-- completed (the orbs were added at `credited_at`), refunded or reversed (`taken_back` orbs were
-- taken off the balance again), failed. The status change to completed and the deposit happen in one
-- transaction, so an order is credited once however often PayPal reports it.
CREATE TABLE IF NOT EXISTS `payment_orders` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `paypal_order_id` VARCHAR(36) NOT NULL,
  `capture_id` VARCHAR(36) NULL DEFAULT NULL,
  `account_id` INT NOT NULL,
  `player_id` INT NOT NULL,
  `pack` VARCHAR(16) NOT NULL,
  `orbs` INT NOT NULL,
  `amount_cents` INT NOT NULL,
  `currency` CHAR(3) NOT NULL,
  `status` VARCHAR(16) NOT NULL DEFAULT 'created',
  `payer_email` VARCHAR(255) NOT NULL DEFAULT '',
  `created_at` BIGINT NOT NULL,
  `credited_at` BIGINT NOT NULL DEFAULT 0,
  `taken_back` INT NOT NULL DEFAULT 0,
  `updated_at` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `payment_orders_paypal` (`paypal_order_id`),
  UNIQUE KEY `payment_orders_capture` (`capture_id`),
  KEY `payment_orders_account` (`account_id`, `status`, `credited_at`),
  CONSTRAINT `payment_orders_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE RESTRICT
) ENGINE = InnoDB;

-- Every webhook PayPal sent with a valid signature, by PayPal's event id, so a repeated event does nothing.
CREATE TABLE IF NOT EXISTS `payment_events` (
  `event_id` VARCHAR(64) NOT NULL,
  `event_type` VARCHAR(64) NOT NULL,
  `order_id` INT UNSIGNED NULL DEFAULT NULL,
  `received_at` BIGINT NOT NULL,
  `result` VARCHAR(64) NOT NULL DEFAULT '',
  PRIMARY KEY (`event_id`),
  KEY `payment_events_order` (`order_id`)
) ENGINE = InnoDB;

-- Messages the game server shows: to the account's character when it is online (`kind` credited,
-- reversed), or to the staff online (`kind` staff). `delivered` is set once shown.
CREATE TABLE IF NOT EXISTS `payment_notices` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `account_id` INT NOT NULL,
  `kind` VARCHAR(16) NOT NULL,
  `orbs` INT NOT NULL DEFAULT 0,
  `text` VARCHAR(255) NOT NULL,
  `created_at` BIGINT NOT NULL,
  `delivered` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `payment_notices_pending` (`delivered`, `account_id`)
) ENGINE = InnoDB;

-- Warp Styles a character owns beyond the defaults, Premium's Beam and staff's (lib/ps/systems/102-warpStyles.lua)
CREATE TABLE IF NOT EXISTS `player_warp_styles` (
  `player_id` INT NOT NULL,
  `style` VARCHAR(24) NOT NULL,
  `obtained_at` BIGINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`player_id`, `style`),
  CONSTRAINT `player_warp_styles_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
