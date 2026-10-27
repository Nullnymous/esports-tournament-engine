-- =====================================================================
-- MatchPoint - esports tournament tracker (CSS326 final project)
-- 01_schema_and_data.sql  (run FIRST in MySQL Workbench, as root)
-- Running it again resets everything -> run 02 and 03 again after it.
-- =====================================================================
DROP DATABASE IF EXISTS matchpoint;
CREATE DATABASE matchpoint;
USE matchpoint;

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

-- logo_url : path of the team logo image, e.g. /logos/tigers.svg (NULL = show initials)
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

-- users : people who log in to the web app (NOT MySQL accounts)
--   developer = manages user accounts + everything an admin can do
--   admin     = manages events, teams, players, matches
--   user      = read only
CREATE TABLE users (
  id            INT          NOT NULL AUTO_INCREMENT,
  username      VARCHAR(100) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role          ENUM('developer','admin','user') NOT NULL DEFAULT 'user',
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_username (username)
) ENGINE = InnoDB;

-- we filter matches by stage a lot
CREATE INDEX idx_matches_stage ON matches (stage_id);

-- ---------------------------------------------------------------------
-- Sample data
-- ---------------------------------------------------------------------
INSERT INTO events (id, name, start_date, end_date) VALUES
 (1, 'SIIT Esports Cup 2026', '2026-11-01', '2026-11-30'),
 (2, 'Rangsit Winter Clash',  '2026-12-10', NULL);

INSERT INTO event_stages (id, event_id, name, format) VALUES
 (1, 1, 'Group Stage', 'Round Robin'),
 (2, 1, 'Playoffs',    'Single Elim'),
 (3, 2, 'Group Stage', 'Round Robin');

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
 (2, 1, NULL, 'active'), (2, 3, NULL, 'active');

INSERT INTO players (id, real_name, handle) VALUES
 (1, 'Krit Somboon', 'krit'),      (2, 'Nattapon Jaidee', 'natt'),   (3, 'Pim Suksai', 'pimz'),
 (4, 'Arthit Wong', 'arty'),       (5, 'Beam Thongdee', 'beam'),     (6, 'Fah Charoen', 'skyfah'),
 (7, 'Ton Rattana', 'tonn'),       (8, 'Mew Kasem', 'mewmew'),       (9, 'Bank Srisuk', 'bankk'),
 (10,'Ice Prasert', 'icee'),       (11,'Gun Chaiyo', 'gunner'),      (12,'Ploy Nimit', 'ployx');

INSERT INTO roster_membership (player_id, team_id, role, joined_at, left_at) VALUES
 (1, 1, 'IGL',    '2026-01-10', NULL), (2, 1, 'Entry',  '2026-01-10', NULL), (3, 1, 'Sniper', '2026-03-01', NULL),
 (4, 2, 'IGL',    '2026-02-01', NULL), (5, 2, 'Entry',  '2026-02-01', NULL), (6, 2, 'Sniper', '2026-02-01', NULL),
 (7, 3, 'IGL',    '2026-01-20', NULL), (8, 3, 'Entry',  '2026-01-20', NULL), (9, 3, 'Support','2026-05-05', NULL),
 (10,4, 'IGL',    '2026-04-01', NULL), (11,4, 'Entry',  '2026-04-01', NULL), (12,4, 'Sniper', '2026-04-01', NULL),
 (12,3, 'Sniper', '2025-06-01', '2026-03-31');   -- Ploy used to play for Wolves

-- winner_team_id is left out on purpose: the trigger fills it in
INSERT INTO matches (id, stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at) VALUES
 (1, 1, 1, 2, 'BO3', 2, 1, 'finished',  '2026-11-01 18:00:00'),
 (2, 1, 3, 4, 'BO3', 0, 2, 'finished',  '2026-11-01 20:00:00'),
 (3, 1, 1, 3, 'BO3', 0, 0, 'scheduled', '2026-11-08 18:00:00'),
 (4, 1, 2, 4, 'BO3', 0, 0, 'scheduled', '2026-11-08 20:00:00');
