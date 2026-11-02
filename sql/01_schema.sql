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
-- Existing databases should apply 07_tournament_change_requests.sql once.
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
