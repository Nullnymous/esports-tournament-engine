-- =====================================================================
-- MatchPoint - reset_demo.sql : ONE file that rebuilds everything
-- (tables + triggers + procedures + app account + sample data)
-- Workbench: File > Open SQL Script > this file > Execute (lightning bolt)
-- Command line: mysql -u root -p < sql/reset_demo.sql
-- After running it: log out and back in on every browser window.
-- This file is 01 + 02 + 03 + 04 joined together. If you change those
-- files, rebuild it:  cat sql/0[1-4]_*.sql > sql/reset_demo.sql  (then re-add this header)
-- =====================================================================


-- ######## sql/01_schema.sql ########

-- ######## sql/01_schema.sql ########
-- =====================================================================
-- MatchPoint - esports tournament tracker (CSS326 final project)
-- 01_schema.sql : the tables (run FIRST in MySQL Workbench, as root)
--
-- Run these files in order for a fresh database:
--   01_schema.sql       tables              (deletes and rebuilds the database)
--   02_routines.sql     triggers + procedures
--   03_accounts.sql     MySQL account the web app uses
--   04_sample_data.sql  sample data + demo logins
-- Running 01 again resets everything, so run 02, 03 and 04 again after it.
-- =====================================================================
DROP DATABASE IF EXISTS matchpoint;
CREATE DATABASE matchpoint;
USE matchpoint;

-- ---------------------------------------------------------------------
-- Tournaments
-- ---------------------------------------------------------------------

-- events : a tournament, e.g. "SIIT Esports Cup 2026"
CREATE TABLE events (
  id         INT          NOT NULL AUTO_INCREMENT,
  name       VARCHAR(150) NOT NULL,
  start_date DATE         NOT NULL,
  end_date   DATE         DEFAULT NULL,
  PRIMARY KEY (id),
  CONSTRAINT chk_event_dates CHECK (end_date IS NULL OR end_date >= start_date)
) ENGINE = InnoDB;

-- event_stages : each event has stages (group stage, playoffs, ...)
CREATE TABLE event_stages (
  id       INT         NOT NULL AUTO_INCREMENT,
  event_id INT         NOT NULL,
  name     VARCHAR(50) NOT NULL,
  format   VARCHAR(20) DEFAULT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_stage_event FOREIGN KEY (event_id) REFERENCES events (id)
) ENGINE = InnoDB;


-- ---------------------------------------------------------------------
-- Teams and players
-- ---------------------------------------------------------------------

-- teams : logo_url = path of the team logo image, e.g. /logos/tigers.svg (NULL = show initials)
CREATE TABLE teams (
  id       INT          NOT NULL AUTO_INCREMENT,
  name     VARCHAR(100) NOT NULL,
  logo_url VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_team_name (name)
) ENGINE = InnoDB;

-- event_teams : many-to-many between events and teams
CREATE TABLE event_teams (
  event_id INT          NOT NULL,
  team_id  INT          NOT NULL,
  seed     VARCHAR(255) DEFAULT NULL,
  status   VARCHAR(50)  DEFAULT 'active',
  PRIMARY KEY (event_id, team_id),
  CONSTRAINT fk_et_event FOREIGN KEY (event_id) REFERENCES events (id),
  CONSTRAINT fk_et_team  FOREIGN KEY (team_id)  REFERENCES teams (id)
) ENGINE = InnoDB;

-- players : one row per person, handle = in-game name
CREATE TABLE players (
  id        INT          NOT NULL AUTO_INCREMENT,
  real_name VARCHAR(100) NOT NULL,
  handle    VARCHAR(50)  NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_player_handle (handle)
) ENGINE = InnoDB;

-- roster_membership : which player is in which team (left_at NULL = still in the team)
CREATE TABLE roster_membership (
  id        INT         NOT NULL AUTO_INCREMENT,
  player_id INT         NOT NULL,
  team_id   INT         NOT NULL,
  role      VARCHAR(45) DEFAULT NULL,
  joined_at DATE        NOT NULL,
  left_at   DATE        DEFAULT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_roster_player FOREIGN KEY (player_id) REFERENCES players (id),
  CONSTRAINT fk_roster_team   FOREIGN KEY (team_id)   REFERENCES teams (id)
) ENGINE = InnoDB;


-- ---------------------------------------------------------------------
-- Matches and results
-- ---------------------------------------------------------------------

-- matches : winner_team_id is filled by a trigger (see 02_routines.sql)
--   team1_id / team2_id can be NULL in a bracket = "TBD", waiting for the winner of an earlier match
--   bracket_round / bracket_slot : where the match sits in a knockout bracket
--     round 1 = first round, slot 1..n from top to bottom. NULL for group-stage matches.
--     the winner of (round r, slot s) goes to (round r+1, slot CEIL(s/2)):
--     odd slot -> team1, even slot -> team2   (see advance_winner in 02_routines.sql)
CREATE TABLE matches (
  id             INT         NOT NULL AUTO_INCREMENT,
  stage_id       INT         NOT NULL,
  team1_id       INT         DEFAULT NULL,
  team2_id       INT         DEFAULT NULL,
  format         VARCHAR(20) NOT NULL DEFAULT 'BO3',
  team1_score    SMALLINT    NOT NULL DEFAULT 0,
  team2_score    SMALLINT    NOT NULL DEFAULT 0,
  winner_team_id INT         DEFAULT NULL,
  status         VARCHAR(20) NOT NULL DEFAULT 'scheduled',
  scheduled_at   TIMESTAMP   NULL DEFAULT NULL,
  bracket_round  TINYINT     DEFAULT NULL,
  bracket_slot   TINYINT     DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_bracket_slot (stage_id, bracket_round, bracket_slot),
  CONSTRAINT fk_match_stage  FOREIGN KEY (stage_id)       REFERENCES event_stages (id),
  CONSTRAINT fk_match_team1  FOREIGN KEY (team1_id)       REFERENCES teams (id),
  CONSTRAINT fk_match_team2  FOREIGN KEY (team2_id)       REFERENCES teams (id),
  CONSTRAINT fk_match_winner FOREIGN KEY (winner_team_id) REFERENCES teams (id),
  CONSTRAINT chk_match_teams CHECK (team1_id <> team2_id),
  CONSTRAINT chk_match_scores CHECK (team1_score >= 0 AND team2_score >= 0),
  CONSTRAINT chk_bracket CHECK ((bracket_round IS NULL AND bracket_slot IS NULL)
                             OR (bracket_round BETWEEN 1 AND 4 AND bracket_slot BETWEEN 1 AND 8))
) ENGINE = InnoDB;

-- match_games : one row per map played in a match
CREATE TABLE match_games (
  id               INT         NOT NULL AUTO_INCREMENT,
  match_id         INT         NOT NULL,
  map_name         VARCHAR(50) NOT NULL,
  team1_rounds     SMALLINT    NOT NULL DEFAULT 0,
  team2_rounds     SMALLINT    NOT NULL DEFAULT 0,
  winner_team_id   INT         DEFAULT NULL,
  duration_seconds INT         DEFAULT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_game_match  FOREIGN KEY (match_id)       REFERENCES matches (id),
  CONSTRAINT fk_game_winner FOREIGN KEY (winner_team_id) REFERENCES teams (id)
) ENGINE = InnoDB;

-- player_game_stats : one row per player per map
CREATE TABLE player_game_stats (
  id                  INT          NOT NULL AUTO_INCREMENT,
  game_id             INT          NOT NULL,
  player_id           INT          NOT NULL,
  team_id             INT          NOT NULL,
  kills               INT          NOT NULL DEFAULT 0,
  deaths              INT          NOT NULL DEFAULT 0,
  assists             INT          NOT NULL DEFAULT 0,
  adr                 DECIMAL(5,1) DEFAULT NULL,
  headshot_percentage DECIMAL(5,2) DEFAULT NULL,
  avg_score           INT          DEFAULT NULL,
  rating              DECIMAL(5,2) DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_stats_game_player (game_id, player_id),
  CONSTRAINT fk_stats_game   FOREIGN KEY (game_id)   REFERENCES match_games (id),
  CONSTRAINT fk_stats_player FOREIGN KEY (player_id) REFERENCES players (id),
  CONSTRAINT fk_stats_team   FOREIGN KEY (team_id)   REFERENCES teams (id)
) ENGINE = InnoDB;


-- ---------------------------------------------------------------------
-- Web app logins
-- ---------------------------------------------------------------------

-- users : people who log in to the web app (NOT MySQL accounts)
--   developer = manages user accounts + requests tournament changes
--   admin     = manages organized events, teams, players, matches
--   user      = read only
CREATE TABLE users (
  id            INT          NOT NULL AUTO_INCREMENT,
  username      VARCHAR(100) NOT NULL,
  display_name  VARCHAR(60)  NOT NULL DEFAULT '',
  profile_picture_url VARCHAR(2048) NULL,
  password_hash VARCHAR(255) NOT NULL,
  role          ENUM('developer','admin','user') NOT NULL DEFAULT 'user',
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_username (username)
) ENGINE = InnoDB;

-- Existing/demo events can be assigned to an admin organizer.
ALTER TABLE events
  ADD COLUMN organizer_id INT DEFAULT NULL,
  ADD CONSTRAINT fk_event_organizer FOREIGN KEY (organizer_id) REFERENCES users (id);

CREATE TABLE tournament_change_requests (
  id            INT          NOT NULL AUTO_INCREMENT,
  event_id      INT          NOT NULL,
  requester_id  INT          NOT NULL,
  message       VARCHAR(2000) NOT NULL,
  status        ENUM('pending','reviewed','declined') NOT NULL DEFAULT 'pending',
  response      VARCHAR(2000) DEFAULT NULL,
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  responded_at  TIMESTAMP    NULL DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_change_requests_event_status (event_id, status, created_at),
  CONSTRAINT fk_change_request_event FOREIGN KEY (event_id) REFERENCES events (id) ON DELETE CASCADE,
  CONSTRAINT fk_change_request_requester FOREIGN KEY (requester_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE = InnoDB;

-- match_comments : signed-in users can discuss completed matches
CREATE TABLE match_comments (
  id         INT          NOT NULL AUTO_INCREMENT,
  match_id   INT          NOT NULL,
  user_id    INT          NOT NULL,
  body       VARCHAR(1000) NOT NULL,
  created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_match_comments_match (match_id, created_at),
  CONSTRAINT fk_match_comment_match FOREIGN KEY (match_id) REFERENCES matches (id) ON DELETE CASCADE,
  CONSTRAINT fk_match_comment_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE = InnoDB;


-- ---------------------------------------------------------------------
-- Indexes
-- ---------------------------------------------------------------------

-- we filter matches by stage a lot
CREATE INDEX idx_matches_stage ON matches (stage_id);

-- ######## sql/02_routines.sql ########
-- =====================================================================
-- MatchPoint - 02_routines.sql  (run SECOND, as root)
--   triggers   : trg_matches_winner_insert / _update
--                fill in the match winner from the scores
--   procedures : event_standings(event_id)  -> wins / losses per team
--                advance_winner(match_id)   -> move a bracket winner to the next round
-- =====================================================================
USE matchpoint;

DROP TRIGGER IF EXISTS trg_matches_winner_insert;
DROP TRIGGER IF EXISTS trg_matches_winner_update;
DROP PROCEDURE IF EXISTS event_standings;
DROP PROCEDURE IF EXISTS advance_winner;

DELIMITER $$

-- ---------------------------------------------------------------------
-- Triggers: set the match winner
-- ---------------------------------------------------------------------

-- When a match is 'finished' the team with more maps wins.
-- Both teams must be known, and a finished match cannot be a draw.
-- Not finished = no winner yet.
CREATE TRIGGER trg_matches_winner_insert
BEFORE INSERT ON matches
FOR EACH ROW
BEGIN
  IF NEW.status = 'finished' THEN
    IF NEW.team1_id IS NULL OR NEW.team2_id IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Both teams must be known before a match can finish.';
    ELSEIF NEW.team1_score > NEW.team2_score THEN
      SET NEW.winner_team_id = NEW.team1_id;
    ELSEIF NEW.team2_score > NEW.team1_score THEN
      SET NEW.winner_team_id = NEW.team2_id;
    ELSE
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A finished match cannot be a draw.';
    END IF;
  ELSE
    SET NEW.winner_team_id = NULL;
  END IF;
END$$

CREATE TRIGGER trg_matches_winner_update
BEFORE UPDATE ON matches
FOR EACH ROW
BEGIN
  IF NEW.status = 'finished' THEN
    IF NEW.team1_id IS NULL OR NEW.team2_id IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Both teams must be known before a match can finish.';
    ELSEIF NEW.team1_score > NEW.team2_score THEN
      SET NEW.winner_team_id = NEW.team1_id;
    ELSEIF NEW.team2_score > NEW.team1_score THEN
      SET NEW.winner_team_id = NEW.team2_id;
    ELSE
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A finished match cannot be a draw.';
    END IF;
  ELSE
    SET NEW.winner_team_id = NULL;
  END IF;
END$$

-- ---------------------------------------------------------------------
-- Procedures
-- ---------------------------------------------------------------------

-- Standings of one event: only finished matches count
CREATE PROCEDURE event_standings(IN p_event_id INT)
BEGIN
  SELECT t.id AS team_id,
         t.name AS team,
         COUNT(m.id) AS played,
         CAST(COALESCE(SUM(CASE WHEN m.winner_team_id = t.id THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS wins,
         CAST(COALESCE(SUM(CASE WHEN m.winner_team_id <> t.id THEN 1 ELSE 0 END), 0) AS UNSIGNED) AS losses
    FROM event_teams et
    JOIN teams t ON t.id = et.team_id
    LEFT JOIN event_stages s ON s.event_id = et.event_id
    LEFT JOIN matches m ON m.stage_id = s.id
                       AND m.status = 'finished'
                       AND (m.team1_id = t.id OR m.team2_id = t.id)
   WHERE et.event_id = p_event_id
   GROUP BY t.id, t.name
   ORDER BY wins DESC, losses ASC, t.name;
END$$

-- Knockout bracket: put the winner of a finished match into the next round.
--   (round r, slot s)  ->  (round r+1, slot CEIL(s/2))
--   odd slot goes to team1, even slot goes to team2
-- If the next match does not exist yet it is created with the other team as TBD (NULL).
-- MySQL does not let a trigger on matches change other rows of matches,
-- so the app CALLs this right after saving a result (same transaction).
CREATE PROCEDURE advance_winner(IN p_match_id INT)
proc: BEGIN
  DECLARE v_stage INT;
  DECLARE v_round INT;
  DECLARE v_slot INT;
  DECLARE v_winner INT;
  DECLARE v_format VARCHAR(20);
  DECLARE v_first_round_slots INT;
  DECLARE v_total_rounds INT;
  DECLARE v_next_slot INT;
  DECLARE v_next_id INT;

  SELECT stage_id, bracket_round, bracket_slot, winner_team_id, format
    INTO v_stage, v_round, v_slot, v_winner, v_format
    FROM matches WHERE id = p_match_id;

  -- not a bracket match, or no winner yet: nothing to do
  IF v_round IS NULL OR v_winner IS NULL THEN
    LEAVE proc;
  END IF;

  -- bracket size comes from the first round: 4 slots -> 8 teams -> 3 rounds
  SET v_first_round_slots = (SELECT MAX(bracket_slot) FROM matches
                              WHERE stage_id = v_stage AND bracket_round = 1);
  SET v_total_rounds = CEIL(LOG2(v_first_round_slots)) + 1;
  IF v_round >= v_total_rounds THEN
    LEAVE proc;   -- this was the final
  END IF;

  SET v_next_slot = CEIL(v_slot / 2);
  SET v_next_id = (SELECT id FROM matches
                    WHERE stage_id = v_stage AND bracket_round = v_round + 1 AND bracket_slot = v_next_slot);

  IF v_next_id IS NULL THEN
    IF v_slot % 2 = 1 THEN
      INSERT INTO matches (stage_id, team1_id, team2_id, format, status, bracket_round, bracket_slot)
      VALUES (v_stage, v_winner, NULL, v_format, 'scheduled', v_round + 1, v_next_slot);
    ELSE
      INSERT INTO matches (stage_id, team1_id, team2_id, format, status, bracket_round, bracket_slot)
      VALUES (v_stage, NULL, v_winner, v_format, 'scheduled', v_round + 1, v_next_slot);
    END IF;
  ELSEIF v_slot % 2 = 1 THEN
    UPDATE matches SET team1_id = v_winner WHERE id = v_next_id AND status <> 'finished';
  ELSE
    UPDATE matches SET team2_id = v_winner WHERE id = v_next_id AND status <> 'finished';
  END IF;
END$$

DELIMITER ;

-- ######## sql/03_accounts.sql ########
-- =====================================================================
-- MatchPoint - 03_accounts.sql  (run THIRD, as root)
-- Least privilege: the web app logs in with its own MySQL account.
-- It can read/change ROWS and run our procedures, nothing else
-- (no CREATE / DROP / ALTER), so even a bug cannot destroy the schema.
-- The password must match DB_PASS in the app's .env file.
-- (The web app's own logins dev / admin / fan are rows in `users`: see 04.)
-- =====================================================================
USE matchpoint;

DROP USER IF EXISTS 'matchpoint_app'@'localhost';
CREATE USER 'matchpoint_app'@'localhost' IDENTIFIED BY 'MatchPoint_App_2026!';

GRANT SELECT, INSERT, UPDATE, DELETE ON matchpoint.* TO 'matchpoint_app'@'localhost';
GRANT EXECUTE ON matchpoint.* TO 'matchpoint_app'@'localhost';

SHOW GRANTS FOR 'matchpoint_app'@'localhost';

-- ######## sql/04_sample_data.sql ########
-- =====================================================================
-- MatchPoint - 04_sample_data.sql  (run FOURTH, after 01, 02 and 03)
-- Small on purpose: 2 events, 8 teams with 3 players each, 10 matches.
-- Runs after 02, so the triggers set every winner and advance_winner
-- builds the playoff bracket, the same way the web app does.
-- Kept unplayed for the live demo: match 3 (Tigers vs Wolves),
-- match 4 (Phoenix vs Rockets) and the playoff Wolves vs Panthers.
-- =====================================================================
USE matchpoint;

-- ---------------------------------------------------------------------
-- Tournaments and their stages
-- ---------------------------------------------------------------------

INSERT INTO events (id, name, start_date, end_date) VALUES
 (1, 'SIIT Esports Cup 2026', '2026-11-20', '2026-11-30'),
 (2, 'Rangsit Winter Clash', '2026-10-25', '2026-11-15');

INSERT INTO event_stages (id, event_id, name, format) VALUES
-- SIIT Esports Cup = knockout only (bracket), Rangsit Winter Clash = round robin only (table)
 (1, 2, 'Group Stage', 'Round Robin'),
 (2, 1, 'Playoffs',    'Single Elim');

-- ---------------------------------------------------------------------
-- Teams, and which teams play in which event
-- ---------------------------------------------------------------------

-- logos: icons from game-icons.net (CC BY 3.0), see public/logos/CREDITS.txt
INSERT INTO teams (id, name, logo_url) VALUES
 (1, 'Bangkok Tigers',     '/logos/tigers.svg'),
 (2, 'Siam Phoenix',       '/logos/phoenix.svg'),
 (3, 'Chao Phraya Wolves', '/logos/wolves.svg'),
 (4, 'Rangsit Rockets',    '/logos/rockets.svg'),
 (5, 'Bangkadi Blaze',     '/logos/blaze.svg'),
 (6, 'Pathum Panthers',    '/logos/panthers.svg'),
 (7, 'Ayutthaya Archers',  '/logos/archers.svg'),
 (8, 'Nonthaburi Owls',    '/logos/owls.svg');

INSERT INTO event_teams (event_id, team_id, seed, status) VALUES
 (1, 1, '1', 'active'), (1, 2, '2', 'active'), (1, 3, '3', 'active'), (1, 4, '4', 'active'),
 (1, 5, '5', 'active'), (1, 6, '6', 'active'), (1, 7, '7', 'active'), (1, 8, '8', 'active'),
 (2, 1, NULL, 'active'), (2, 2, NULL, 'active'), (2, 3, NULL, 'active'), (2, 4, NULL, 'active');

-- ---------------------------------------------------------------------
-- Players and their teams
-- ---------------------------------------------------------------------

INSERT INTO players (id, real_name, handle) VALUES
 -- Bangkok Tigers
 (1, 'Krit Somboon', 'krit'), (2, 'Nattapon Jaidee', 'natt'), (3, 'Pim Suksai', 'pimz'),
 -- Siam Phoenix
 (4, 'Arthit Wong', 'arty'), (5, 'Beam Thongdee', 'beam'), (6, 'Fah Charoen', 'skyfah'),
 -- Chao Phraya Wolves
 (7, 'Ton Rattana', 'tonn'), (8, 'Mew Kasem', 'mewmew'), (9, 'Bank Srisuk', 'bankk'),
 -- Rangsit Rockets
 (10, 'Ice Prasert', 'icee'), (11, 'Gun Chaiyo', 'gunner'), (12, 'Ploy Nimit', 'ployx'),
 -- Bangkadi Blaze
 (13, 'Kao Sukprasert', 'kaoo'), (14, 'Earth Phrom', 'earthh'), (15, 'Namtan Ruang', 'namtan'),
 -- Pathum Panthers
 (16, 'Toey Amarin', 'toeyy'), (17, 'Golf Jaroen', 'golff'), (18, 'Nook Prasit', 'nookie'),
 -- Ayutthaya Archers
 (19, 'Peach Nakorn', 'peachy'), (20, 'Boss Yodsak', 'bosss'), (21, 'Aom Chanida', 'aomm'),
 -- Nonthaburi Owls
 (22, 'Joe Pakorn', 'joee'), (23, 'Kwan Sutida', 'kwann'), (24, 'Max Thirawat', 'maxx');

-- left_at NULL = still in the team
INSERT INTO roster_membership (player_id, team_id, role, joined_at, left_at) VALUES
 -- Bangkok Tigers
 (1, 1, 'IGL', '2026-01-10', NULL), (2, 1, 'Entry', '2026-01-10', NULL), (3, 1, 'Sniper', '2026-03-01', NULL),
 -- Siam Phoenix
 (4, 2, 'IGL', '2026-02-01', NULL), (5, 2, 'Entry', '2026-02-01', NULL), (6, 2, 'Sniper', '2026-02-01', NULL),
 -- Chao Phraya Wolves
 (7, 3, 'IGL', '2026-01-20', NULL), (8, 3, 'Entry', '2026-01-20', NULL), (9, 3, 'Support', '2026-05-05', NULL),
 -- Rangsit Rockets
 (10, 4, 'IGL', '2026-04-01', NULL), (11, 4, 'Entry', '2026-04-01', NULL), (12, 4, 'Sniper', '2026-04-01', NULL),
 -- Bangkadi Blaze
 (13, 5, 'IGL', '2026-02-01', NULL), (14, 5, 'Entry', '2026-02-01', NULL), (15, 5, 'Sniper', '2026-02-01', NULL),
 -- Pathum Panthers
 (16, 6, 'IGL', '2026-03-01', NULL), (17, 6, 'Entry', '2026-03-01', NULL), (18, 6, 'Sniper', '2026-03-01', NULL),
 -- Ayutthaya Archers
 (19, 7, 'IGL', '2026-02-15', NULL), (20, 7, 'Entry', '2026-02-15', NULL), (21, 7, 'Sniper', '2026-02-15', NULL),
 -- Nonthaburi Owls
 (22, 8, 'IGL', '2026-04-01', NULL), (23, 8, 'Entry', '2026-04-01', NULL), (24, 8, 'Sniper', '2026-04-01', NULL),
 -- an earlier team: Ploy played for Chao Phraya Wolves before Rangsit Rockets
 (12, 3, 'Sniper', '2025-06-01', '2026-03-31');

-- ---------------------------------------------------------------------
-- Rangsit Winter Clash group stage: 4 teams, everyone plays everyone once
-- (6 matches: 2 played, 4 still to play)
-- ---------------------------------------------------------------------

-- winner_team_id is left out on purpose: the trigger fills it in
INSERT INTO matches (id, stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at) VALUES
 (1, 1, 1, 2, 'BO3', 2, 1, 'finished',  '2026-11-01 18:00:00'),
 (2, 1, 3, 4, 'BO3', 0, 2, 'finished',  '2026-11-01 20:00:00'),
 (3, 1, 1, 3, 'BO3', 0, 0, 'scheduled', '2026-11-08 18:00:00'),
 (4, 1, 2, 4, 'BO3', 0, 0, 'scheduled', '2026-11-08 20:00:00'),
 (5, 1, 1, 4, 'BO3', 0, 0, 'scheduled', '2026-11-15 18:00:00'),
 (6, 1, 2, 3, 'BO3', 0, 0, 'scheduled', '2026-11-15 20:00:00');

-- every map of the 2 played matches, and each player's stats on it
INSERT INTO match_games (id, match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (1, 1, 'Mirage',  13, 9,  1, 2400),
 (2, 1, 'Inferno', 10, 13, 2, 2650),
 (3, 1, 'Nuke',    13, 11, 1, 2810),
 (4, 2, 'Ancient', 7,  13, 4, 2100),
 (5, 2, 'Anubis',  11, 13, 4, 2500);

INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (1, 1, 1, 18, 12, 5, 88.4, 45.50, 230, 1.21),
 (1, 2, 1, 20, 15, 3, 95.1, 52.00, 245, 1.30),
 (1, 3, 1, 15, 10, 2, 76.0, 33.30, 210, 1.15),
 (1, 4, 2, 12, 17, 6, 70.2, 41.70, 180, 0.88),
 (1, 5, 2, 14, 18, 2, 74.9, 50.00, 190, 0.92),
 (1, 6, 2, 10, 16, 4, 61.3, 30.00, 160, 0.79),
 (2, 1, 1, 10, 21, 4, 58.9, 41.66, 154, 0.86),
 (2, 2, 1, 10, 18, 4, 69.1, 34.22, 173, 0.91),
 (2, 3, 1, 10, 19, 8, 75.2, 51.19, 199, 0.89),
 (2, 4, 2, 14, 13, 3, 84.8, 31.13, 230, 1.27),
 (2, 5, 2, 14, 15, 5, 97.8, 53.39, 228, 1.19),
 (2, 6, 2, 24, 9, 7, 87.1, 53.77, 214, 2.15),
 (3, 1, 1, 21, 12, 6, 96.4, 43.55, 210, 1.64),
 (3, 2, 1, 22, 16, 3, 95.8, 37.15, 231, 1.44),
 (3, 3, 1, 21, 15, 3, 88.9, 38.5, 247, 1.45),
 (3, 4, 2, 17, 16, 6, 78.2, 34.48, 155, 1.18),
 (3, 5, 2, 13, 18, 2, 75.5, 47.1, 184, 1.0),
 (3, 6, 2, 10, 17, 6, 67.8, 40.28, 201, 0.92),
 (4, 7, 3, 14, 17, 3, 70.2, 30.47, 205, 1.05),
 (4, 8, 3, 17, 15, 2, 70.1, 36.09, 168, 1.22),
 (4, 9, 3, 9, 16, 3, 61.7, 42.66, 183, 0.91),
 (4, 10, 4, 14, 9, 8, 84.8, 49.29, 203, 1.54),
 (4, 11, 4, 14, 16, 2, 85.7, 54.07, 218, 1.16),
 (4, 12, 4, 18, 16, 2, 85.4, 43.4, 215, 1.3),
 (5, 7, 3, 17, 16, 3, 58.8, 32.74, 174, 1.18),
 (5, 8, 3, 10, 17, 5, 63.3, 37.83, 172, 0.92),
 (5, 9, 3, 17, 20, 6, 75.0, 44.6, 162, 1.07),
 (5, 10, 4, 20, 10, 8, 87.5, 30.45, 224, 1.78),
 (5, 11, 4, 21, 16, 6, 96.7, 48.98, 235, 1.4),
 (5, 12, 4, 17, 16, 7, 97.3, 49.33, 238, 1.26);

-- ---------------------------------------------------------------------
-- Playoffs: 8-team knockout bracket
-- ---------------------------------------------------------------------

-- Round 1: three matches already played, slot 4 (Wolves vs Panthers) still to play
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (2, 1, 8, 'BO3', 2, 0, 'finished',  '2026-11-21 13:00:00', 1, 1),
 (2, 4, 5, 'BO3', 2, 1, 'finished',  '2026-11-21 16:00:00', 1, 2),
 (2, 2, 7, 'BO3', 1, 2, 'finished',  '2026-11-22 13:00:00', 1, 3),
 (2, 3, 6, 'BO3', 0, 0, 'scheduled', '2026-11-22 16:00:00', 1, 4);

-- push the round 1 winners forward (creates the semi-finals)
SET @m = (SELECT id FROM matches WHERE stage_id = 2 AND bracket_round = 1 AND bracket_slot = 1);
CALL advance_winner(@m);
SET @m = (SELECT id FROM matches WHERE stage_id = 2 AND bracket_round = 1 AND bracket_slot = 2);
CALL advance_winner(@m);
SET @m = (SELECT id FROM matches WHERE stage_id = 2 AND bracket_round = 1 AND bracket_slot = 3);
CALL advance_winner(@m);

-- every map of the 3 played playoff matches, and each player's stats on it
-- Bangkok Tigers 2 : 0 Nonthaburi Owls
SET @m = (SELECT id FROM matches WHERE stage_id = 2 AND bracket_round = 1 AND bracket_slot = 1);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 13, 6, 1, 2223);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 13, 13, 6, 66.6, 35.02, 162, 0.79),
 (@g, 2, 1, 14, 11, 2, 72.5, 50.83, 177, 0.98),
 (@g, 3, 1, 19, 10, 8, 106.0, 56.27, 268, 1.55),
 (@g, 22, 8, 13, 12, 9, 64.3, 27.21, 160, 0.82),
 (@g, 23, 8, 11, 16, 3, 59.9, 44.46, 129, 0.58),
 (@g, 24, 8, 13, 15, 9, 65.0, 37.96, 161, 0.71);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Inferno', 13, 3, 1, 1680);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 9, 12, 1, 70.9, 44.45, 182, 0.69),
 (@g, 2, 1, 12, 10, 8, 82.9, 28.89, 217, 1.01),
 (@g, 3, 1, 16, 8, 9, 98.0, 52.98, 238, 1.55),
 (@g, 22, 8, 11, 14, 1, 66.0, 35.19, 157, 0.67),
 (@g, 23, 8, 7, 14, 6, 43.1, 37.50, 102, 0.4),
 (@g, 24, 8, 10, 13, 7, 77.6, 28.93, 185, 0.74);

-- Rangsit Rockets 2 : 1 Bangkadi Blaze
SET @m = (SELECT id FROM matches WHERE stage_id = 2 AND bracket_round = 1 AND bracket_slot = 2);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 11, 13, 5, 2592);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 16, 19, 3, 77.7, 52.07, 193, 0.78),
 (@g, 11, 4, 15, 18, 6, 67.0, 35.68, 149, 0.7),
 (@g, 12, 4, 14, 14, 3, 56.5, 51.88, 147, 0.73),
 (@g, 13, 5, 18, 14, 1, 86.0, 54.20, 223, 1.08),
 (@g, 14, 5, 19, 11, 6, 83.7, 41.68, 196, 1.31),
 (@g, 15, 5, 14, 13, 5, 62.8, 56.93, 165, 0.81);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Anubis', 16, 14, 4, 3360);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 19, 18, 9, 60.4, 59.20, 144, 0.78),
 (@g, 11, 4, 20, 18, 7, 79.3, 54.19, 207, 0.94),
 (@g, 12, 4, 25, 15, 1, 78.2, 49.00, 175, 1.24),
 (@g, 13, 5, 23, 23, 5, 89.3, 52.87, 223, 0.95),
 (@g, 14, 5, 20, 22, 4, 76.1, 55.91, 190, 0.81),
 (@g, 15, 5, 19, 23, 8, 60.0, 59.67, 135, 0.65);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Dust2', 13, 7, 4, 2180);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 14, 14, 8, 71.0, 59.78, 166, 0.82),
 (@g, 11, 4, 14, 14, 4, 72.0, 38.81, 190, 0.83),
 (@g, 12, 4, 14, 10, 8, 73.9, 29.78, 197, 1.06),
 (@g, 13, 5, 13, 13, 2, 79.7, 43.59, 197, 0.88),
 (@g, 14, 5, 12, 15, 4, 63.3, 57.06, 143, 0.66),
 (@g, 15, 5, 12, 18, 5, 71.0, 38.86, 163, 0.64);

-- Siam Phoenix 1 : 2 Ayutthaya Archers
SET @m = (SELECT id FROM matches WHERE stage_id = 2 AND bracket_round = 1 AND bracket_slot = 3);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Dust2', 16, 14, 2, 3330);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 22, 17, 2, 86.0, 33.00, 209, 1.09),
 (@g, 5, 2, 22, 14, 7, 77.5, 37.67, 182, 1.18),
 (@g, 6, 2, 19, 23, 5, 63.3, 33.71, 157, 0.68),
 (@g, 19, 7, 16, 24, 7, 59.5, 32.01, 150, 0.56),
 (@g, 20, 7, 17, 22, 4, 54.2, 46.07, 138, 0.59),
 (@g, 21, 7, 20, 17, 2, 73.0, 49.66, 189, 0.93);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Train', 3, 13, 7, 1888);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 8, 12, 3, 54.2, 29.31, 148, 0.53),
 (@g, 5, 2, 11, 11, 9, 66.2, 32.65, 172, 0.79),
 (@g, 6, 2, 10, 15, 4, 57.1, 37.58, 151, 0.55),
 (@g, 19, 7, 12, 9, 7, 81.2, 40.60, 208, 1.07),
 (@g, 20, 7, 15, 9, 8, 105.1, 32.57, 259, 1.42),
 (@g, 21, 7, 16, 7, 9, 108.7, 49.64, 254, 1.78);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 9, 13, 7, 2354);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 11, 19, 3, 49.2, 30.04, 115, 0.45),
 (@g, 5, 2, 18, 12, 9, 89.0, 50.35, 219, 1.22),
 (@g, 6, 2, 11, 20, 5, 45.6, 39.36, 95, 0.41),
 (@g, 19, 7, 17, 13, 5, 81.7, 44.71, 185, 1.06),
 (@g, 20, 7, 15, 13, 5, 70.7, 28.89, 171, 0.91),
 (@g, 21, 7, 19, 11, 4, 93.0, 40.73, 234, 1.37);

-- ---------------------------------------------------------------------
-- Demo logins for the web app (password = scrypt hash)
-- ---------------------------------------------------------------------

--   dev   / dev12345    developer
--   admin / admin1234   admin
--   fan   / fan12345    user
INSERT INTO users (username, password_hash, role) VALUES
 ('dev',   'scrypt$34ec357a3797efca96ab9c67706c5f60$3a73de6c0c421bc237703da164ea19a4ffda53365a03dd15c43c85cd037ede8657747e13d6a28f0da2ef3cb6d577efaa40fb0ce5a90d53e36e1d60ab34ed3db3', 'developer'),
 ('admin', 'scrypt$0ee1b02e7dea8cf4141e1d9882c772eb$00b893f864b2b2c8fb733501de8c516c50f446fd56ac23ab2c2429ba5c2c7852962506f9a5776a47de11fffb8500617f94d4b06dee5811f70f9b2ce08cf6f25c', 'admin'),
 ('fan',   'scrypt$ba73ecea8b65bc6d10ca6ce40008ca44$2a85502e9a3929bfa1d6fc4027fec7cdf1b15d28561523cc6bab4d41266aea3abbd54e26b5625433b981c175d4fc87f1d246bd5f5c8455927039c2c1235f045b', 'user'),
 ('admin2', 'scrypt$0ee1b02e7dea8cf4141e1d9882c772eb$00b893f864b2b2c8fb733501de8c516c50f446fd56ac23ab2c2429ba5c2c7852962506f9a5776a47de11fffb8500617f94d4b06dee5811f70f9b2ce08cf6f25c', 'admin');

UPDATE events SET organizer_id = 2 WHERE id = 1;
UPDATE events SET organizer_id = 4 WHERE id = 2;

-- ---------------------------------------------------------------------
-- Quick checks
-- ---------------------------------------------------------------------

SELECT 'teams' AS what, COUNT(*) AS how_many FROM teams
UNION ALL SELECT 'players', COUNT(*) FROM players
UNION ALL SELECT 'matches', COUNT(*) FROM matches
UNION ALL SELECT 'maps', COUNT(*) FROM match_games
UNION ALL SELECT 'logins', COUNT(*) FROM users;
SELECT id, bracket_round AS rnd, bracket_slot AS slot, team1_id, team2_id, team1_score, team2_score, status, winner_team_id
  FROM matches WHERE stage_id = 2 ORDER BY bracket_round, bracket_slot;
CALL event_standings(1);
