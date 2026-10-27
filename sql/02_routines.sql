-- =====================================================================
-- MatchPoint - 02_routines.sql  (run SECOND, as root)
--   triggers   : fill in the match winner from the scores
--   procedures : event_standings(event_id)   -> wins / losses per team
--                advance_winner(match_id)    -> move a bracket winner to the next round
--   then the sample maps, player stats and playoff bracket
-- =====================================================================
USE matchpoint;

DROP TRIGGER IF EXISTS trg_matches_winner_insert;
DROP TRIGGER IF EXISTS trg_matches_winner_update;
DROP PROCEDURE IF EXISTS event_standings;
DROP PROCEDURE IF EXISTS advance_winner;

DELIMITER $$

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

-- The two seeded finished matches were inserted before the trigger existed,
-- so "touch" them once to let the update trigger set the winner.
UPDATE matches SET status = status WHERE status = 'finished';

-- Sample maps + player stats for the first two group matches (every map)
DELETE FROM player_game_stats;
DELETE FROM match_games;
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

-- Sample playoff bracket for SIIT Esports Cup (stage 2 = Playoffs, 8 teams)
-- Round 1: three matches already played, slot 4 still to play (good for a live demo)
DELETE FROM matches WHERE stage_id = 2 AND bracket_round IS NOT NULL;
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

-- quick checks
SELECT id, bracket_round AS rnd, bracket_slot AS slot, team1_id, team2_id, team1_score, team2_score, status, winner_team_id
  FROM matches WHERE stage_id = 2 ORDER BY bracket_round, bracket_slot;
CALL event_standings(1);
