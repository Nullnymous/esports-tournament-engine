-- =====================================================================
-- MatchPoint - 04_more_data.sql  (run FOURTH, after 01, 02 and 03)
-- Small on purpose: just enough so every page has something to show.
--   * 3 players for each of the teams that had none (Blaze, Panthers, Archers, Owls)
--   * maps + player stats for the 3 playoff matches that 02 already finished
-- The demo matches (match 3, match 4, Wolves vs Panthers) are not touched.
-- =====================================================================
USE matchpoint;

INSERT INTO players (id, real_name, handle) VALUES
 (13, 'Kao Sukprasert', 'kaoo'),
 (14, 'Earth Phrom', 'earthh'),
 (15, 'Namtan Ruang', 'namtan'),
 (16, 'Toey Amarin', 'toeyy'),
 (17, 'Golf Jaroen', 'golff'),
 (18, 'Nook Prasit', 'nookie'),
 (19, 'Peach Nakorn', 'peachy'),
 (20, 'Boss Yodsak', 'bosss'),
 (21, 'Aom Chanida', 'aomm'),
 (22, 'Joe Pakorn', 'joee'),
 (23, 'Kwan Sutida', 'kwann'),
 (24, 'Max Thirawat', 'maxx');

INSERT INTO roster_membership (player_id, team_id, role, joined_at, left_at) VALUES
 (13, 5, 'IGL', '2026-02-01', NULL),
 (14, 5, 'Entry', '2026-02-01', NULL),
 (15, 5, 'Sniper', '2026-02-01', NULL),
 (16, 6, 'IGL', '2026-03-01', NULL),
 (17, 6, 'Entry', '2026-03-01', NULL),
 (18, 6, 'Sniper', '2026-03-01', NULL),
 (19, 7, 'IGL', '2026-02-15', NULL),
 (20, 7, 'Entry', '2026-02-15', NULL),
 (21, 7, 'Sniper', '2026-02-15', NULL),
 (22, 8, 'IGL', '2026-04-01', NULL),
 (23, 8, 'Entry', '2026-04-01', NULL),
 (24, 8, 'Sniper', '2026-04-01', NULL);

-- maps + stats for the playoff matches already played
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

-- quick checks
SELECT COUNT(*) AS players FROM players;
SELECT status, COUNT(*) AS matches FROM matches GROUP BY status;
