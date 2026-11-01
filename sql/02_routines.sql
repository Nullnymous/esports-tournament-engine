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
