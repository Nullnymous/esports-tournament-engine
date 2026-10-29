-- =====================================================================
-- MatchPoint - 04_more_data.sql  (run FOURTH, after 01, 02 and 03)
-- More sample data so every page has something to show:
--   * 5 players in every team, 4 new teams, 2 free agents, some team history
--   * SIIT Esports Cup: the full group stage (every team plays every team once)
--     - Nov 1-6 finished, Nov 8 one live match, Nov 11-14 still to play
--   * Rangsit Winter Clash: 8 teams + group stage schedule (all to play)
--   * SIIT Freshy Cup 2026: an old event that is already over (4-team bracket)
--   * maps + player stats for the playoff matches that 02 already finished
-- Winners are filled in by the trigger from 02, so run 02 first.
-- The matches used in the demo (match 3, match 4, Wolves vs Panthers)
-- are not touched.
-- =====================================================================
USE matchpoint;

-- ---------- teams and players ----------
INSERT INTO teams (id, name, logo_url) VALUES
 (9, 'Lat Krabang Lions', NULL),
 (10, 'Chiang Mai Cobras', NULL),
 (11, 'Korat Knights', NULL),
 (12, 'Phuket Sharks', NULL);

INSERT INTO players (id, real_name, handle) VALUES
 (13, 'Tae Boonmee', 'taee'),
 (14, 'Nont Kittisak', 'nontt'),
 (15, 'May Sirikul', 'maymay'),
 (16, 'Ohm Pattana', 'ohmz'),
 (17, 'Jay Wattana', 'jayw'),
 (18, 'Fern Saelim', 'fernn'),
 (19, 'Pond Thanakorn', 'pondd'),
 (20, 'Mild Chaiwat', 'mildy'),
 (21, 'Kao Sukprasert', 'kaoo'),
 (22, 'Earth Phrom', 'earthh'),
 (23, 'Namtan Ruang', 'namtan'),
 (24, 'Oat Siripong', 'oatt'),
 (25, 'Bow Kanya', 'boww'),
 (26, 'Toey Amarin', 'toeyy'),
 (27, 'Golf Jaroen', 'golff'),
 (28, 'Nook Prasit', 'nookie'),
 (29, 'Win Tanawat', 'winn'),
 (30, 'Prae Wongsa', 'praee'),
 (31, 'Peach Nakorn', 'peachy'),
 (32, 'Boss Yodsak', 'bosss'),
 (33, 'Aom Chanida', 'aomm'),
 (34, 'Film Kittipat', 'filmm'),
 (35, 'New Sakda', 'neww'),
 (36, 'Joe Pakorn', 'joee'),
 (37, 'Kwan Sutida', 'kwann'),
 (38, 'Max Thirawat', 'maxx'),
 (39, 'Nan Phakawat', 'nann'),
 (40, 'Top Supachai', 'topp'),
 (41, 'Mint Rawee', 'mintt'),
 (42, 'Big Anan', 'bigg'),
 (43, 'Fluke Natthapat', 'flukee'),
 (44, 'Dao Pimchanok', 'daoo'),
 (45, 'Pete Somsak', 'petee'),
 (46, 'Guy Teerapat', 'guyy'),
 (47, 'Noon Sasithorn', 'noonn'),
 (48, 'Tle Wirat', 'tlee'),
 (49, 'Gift Arisa', 'giftt'),
 (50, 'Art Chakrit', 'artt'),
 (51, 'Mook Duangjai', 'mookk'),
 (52, 'Benz Weerapong', 'benzz'),
 (53, 'Pang Ratree', 'pangg'),
 (54, 'Champ Kiat', 'champ'),
 (55, 'Yo Panupong', 'yoyo'),
 (56, 'Sun Thitima', 'sunn'),
 (57, 'Ball Narong', 'balll'),
 (58, 'Jane Orawan', 'janee'),
 (59, 'Tar Itthi', 'tarr'),
 (60, 'Bew Suda', 'beww'),
 (61, 'Kong Phichit', 'kongg'),
 (62, 'Ying Malee', 'yingg');

-- the last 2 players have no team yet (free agents, good for the transfer demo)
INSERT INTO roster_membership (player_id, team_id, role, joined_at, left_at) VALUES
 (13, 1, 'Support', '2026-06-01', NULL),
 (14, 1, 'Lurker', '2026-06-01', NULL),
 (15, 2, 'Support', '2026-05-15', NULL),
 (16, 2, 'Lurker', '2026-05-15', NULL),
 (17, 3, 'Support', '2026-06-10', NULL),
 (18, 3, 'Lurker', '2026-06-10', NULL),
 (19, 4, 'Support', '2026-07-01', NULL),
 (20, 4, 'Lurker', '2026-07-01', NULL),
 (21, 5, 'IGL', '2026-02-01', NULL),
 (22, 5, 'Entry', '2026-02-01', NULL),
 (23, 5, 'Sniper', '2026-02-01', NULL),
 (24, 5, 'Support', '2026-02-01', NULL),
 (25, 5, 'Lurker', '2026-02-01', NULL),
 (26, 6, 'IGL', '2026-03-01', NULL),
 (27, 6, 'Entry', '2026-03-01', NULL),
 (28, 6, 'Sniper', '2026-03-01', NULL),
 (29, 6, 'Support', '2026-03-01', NULL),
 (30, 6, 'Lurker', '2026-03-01', NULL),
 (31, 7, 'IGL', '2026-02-15', NULL),
 (32, 7, 'Entry', '2026-02-15', NULL),
 (33, 7, 'Sniper', '2026-02-15', NULL),
 (34, 7, 'Support', '2026-02-15', NULL),
 (35, 7, 'Lurker', '2026-02-15', NULL),
 (36, 8, 'IGL', '2026-04-01', NULL),
 (37, 8, 'Entry', '2026-04-01', NULL),
 (38, 8, 'Sniper', '2026-04-01', NULL),
 (39, 8, 'Support', '2026-04-01', NULL),
 (40, 8, 'Lurker', '2026-04-01', NULL),
 (41, 9, 'IGL', '2026-07-01', NULL),
 (42, 9, 'Entry', '2026-07-01', NULL),
 (43, 9, 'Sniper', '2026-07-01', NULL),
 (44, 9, 'Support', '2026-07-01', NULL),
 (45, 9, 'Lurker', '2026-07-01', NULL),
 (46, 10, 'IGL', '2026-08-01', NULL),
 (47, 10, 'Entry', '2026-08-01', NULL),
 (48, 10, 'Sniper', '2026-08-01', NULL),
 (49, 10, 'Support', '2026-08-01', NULL),
 (50, 10, 'Lurker', '2026-08-01', NULL),
 (51, 11, 'IGL', '2026-08-15', NULL),
 (52, 11, 'Entry', '2026-08-15', NULL),
 (53, 11, 'Sniper', '2026-08-15', NULL),
 (54, 11, 'Support', '2026-08-15', NULL),
 (55, 11, 'Lurker', '2026-08-15', NULL),
 (56, 12, 'IGL', '2026-09-01', NULL),
 (57, 12, 'Entry', '2026-09-01', NULL),
 (58, 12, 'Sniper', '2026-09-01', NULL),
 (59, 12, 'Support', '2026-09-01', NULL),
 (60, 12, 'Lurker', '2026-09-01', NULL),
 (29, 8, 'Support', '2025-09-01', '2026-02-28'),
 (32, 5, 'Entry', '2025-11-01', '2026-02-10'),
 (41, 2, 'Support', '2026-01-05', '2026-05-31');

-- the new Support / Lurker players of teams 1-4 also played the first two group matches
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (1, 13, 1, 17, 12, 5, 86.3, 46.90, 198, 1.15),
 (1, 14, 1, 17, 11, 9, 75.4, 25.43, 176, 1.15),
 (1, 15, 2, 13, 16, 1, 70.2, 41.65, 165, 0.71),
 (1, 16, 2, 15, 16, 8, 65.4, 51.41, 170, 0.75);
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (2, 13, 1, 14, 19, 3, 56.8, 35.19, 135, 0.58),
 (2, 14, 1, 14, 14, 6, 60.0, 37.50, 142, 0.75),
 (2, 15, 2, 18, 16, 4, 80.0, 51.75, 195, 0.95),
 (2, 16, 2, 19, 14, 9, 86.8, 41.05, 221, 1.13);
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (3, 13, 1, 20, 15, 8, 92.6, 31.34, 226, 1.15),
 (3, 14, 1, 19, 14, 9, 82.4, 54.65, 193, 1.1),
 (3, 15, 2, 11, 18, 1, 40.7, 40.47, 110, 0.41),
 (3, 16, 2, 15, 16, 9, 76.7, 25.71, 173, 0.83);
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (4, 17, 3, 11, 13, 8, 59.1, 36.17, 150, 0.66),
 (4, 18, 3, 11, 14, 8, 67.1, 56.93, 176, 0.68),
 (4, 19, 4, 13, 13, 7, 61.2, 42.09, 139, 0.76),
 (4, 20, 4, 18, 9, 5, 86.3, 47.47, 222, 1.48);
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (5, 17, 3, 18, 18, 7, 86.4, 59.12, 196, 0.93),
 (5, 18, 3, 15, 17, 1, 74.5, 57.43, 174, 0.78),
 (5, 19, 4, 19, 14, 8, 85.7, 52.08, 197, 1.12),
 (5, 20, 4, 24, 12, 6, 103.9, 31.16, 250, 1.59);

-- ---------- SIIT Esports Cup 2026 : rest of the group stage ----------
-- Bangkadi Blaze vs Pathum Panthers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 5, 6, 'BO3', 2, 0, 'finished', '2026-11-01 14:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Dust2', 13, 8, 5, 2184);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 21, 5, 17, 12, 8, 88.7, 55.02, 212, 1.17),
 (@g, 22, 5, 19, 11, 4, 89.4, 44.88, 215, 1.35),
 (@g, 23, 5, 13, 16, 1, 64.2, 58.65, 169, 0.67),
 (@g, 24, 5, 13, 13, 5, 65.2, 56.32, 147, 0.78),
 (@g, 25, 5, 22, 10, 9, 109.4, 59.91, 259, 1.74),
 (@g, 26, 6, 11, 16, 4, 61.5, 49.48, 162, 0.59),
 (@g, 27, 6, 11, 15, 8, 53.4, 59.71, 142, 0.56),
 (@g, 28, 6, 11, 16, 7, 46.8, 33.93, 113, 0.49),
 (@g, 29, 6, 11, 17, 3, 53.5, 58.26, 126, 0.51),
 (@g, 30, 6, 13, 14, 9, 62.7, 47.17, 158, 0.73);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Inferno', 13, 7, 5, 2240);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 21, 5, 16, 11, 2, 75.9, 44.76, 182, 1.11),
 (@g, 22, 5, 13, 12, 6, 71.3, 35.46, 189, 0.87),
 (@g, 23, 5, 14, 15, 3, 83.7, 47.92, 213, 0.87),
 (@g, 24, 5, 13, 12, 8, 72.9, 29.31, 193, 0.88),
 (@g, 25, 5, 17, 11, 4, 87.6, 32.65, 223, 1.23),
 (@g, 26, 6, 13, 17, 3, 59.2, 37.58, 156, 0.62),
 (@g, 27, 6, 12, 14, 7, 62.4, 53.52, 157, 0.69),
 (@g, 28, 6, 13, 17, 8, 63.2, 47.23, 167, 0.64),
 (@g, 29, 6, 9, 17, 9, 53.3, 33.05, 126, 0.45),
 (@g, 30, 6, 12, 13, 4, 60.1, 30.04, 141, 0.71);

-- Ayutthaya Archers vs Nonthaburi Owls
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 7, 8, 'BO3', 0, 2, 'finished', '2026-11-01 16:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Train', 14, 16, 8, 3060);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 31, 7, 21, 19, 5, 71.8, 25.68, 179, 0.89),
 (@g, 32, 7, 15, 24, 5, 56.3, 28.56, 121, 0.52),
 (@g, 33, 7, 20, 22, 5, 62.7, 41.73, 150, 0.72),
 (@g, 34, 7, 18, 24, 4, 63.4, 50.30, 155, 0.64),
 (@g, 35, 7, 17, 22, 1, 60.3, 53.76, 140, 0.63),
 (@g, 36, 8, 19, 21, 8, 73.8, 51.78, 197, 0.79),
 (@g, 37, 8, 24, 18, 6, 93.9, 28.63, 236, 1.16),
 (@g, 38, 8, 21, 18, 9, 71.7, 34.82, 191, 0.92),
 (@g, 39, 8, 24, 18, 2, 89.8, 54.18, 228, 1.13),
 (@g, 40, 8, 22, 20, 8, 84.9, 45.14, 208, 0.97);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 9, 13, 8, 2618);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 31, 7, 13, 15, 1, 63.8, 27.04, 149, 0.7),
 (@g, 32, 7, 12, 21, 7, 65.6, 39.54, 161, 0.55),
 (@g, 33, 7, 11, 17, 9, 52.3, 59.05, 112, 0.5),
 (@g, 34, 7, 14, 17, 9, 73.7, 47.73, 182, 0.74),
 (@g, 35, 7, 18, 14, 4, 83.6, 47.75, 195, 1.06),
 (@g, 36, 8, 15, 12, 6, 75.6, 48.41, 186, 0.99),
 (@g, 37, 8, 18, 13, 7, 78.5, 47.12, 179, 1.08),
 (@g, 38, 8, 19, 15, 6, 94.4, 55.03, 245, 1.13),
 (@g, 39, 8, 17, 13, 3, 85.5, 59.47, 208, 1.09),
 (@g, 40, 8, 16, 11, 4, 77.4, 45.54, 199, 1.12);

-- Bangkok Tigers vs Rangsit Rockets
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 1, 4, 'BO3', 0, 2, 'finished', '2026-11-02 14:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Mirage', 9, 13, 4, 2596);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 9, 21, 1, 44.8, 39.81, 120, 0.4),
 (@g, 2, 1, 14, 19, 5, 67.1, 41.66, 154, 0.65),
 (@g, 3, 1, 15, 13, 7, 79.7, 26.97, 179, 0.97),
 (@g, 13, 1, 12, 16, 5, 57.1, 39.36, 144, 0.59),
 (@g, 14, 1, 17, 14, 9, 81.7, 56.74, 190, 1.01),
 (@g, 10, 4, 17, 13, 9, 89.9, 28.15, 227, 1.12),
 (@g, 11, 4, 13, 14, 8, 60.0, 43.86, 149, 0.71),
 (@g, 12, 4, 18, 11, 4, 87.4, 42.38, 219, 1.28),
 (@g, 19, 4, 17, 14, 3, 83.2, 41.50, 203, 1.02),
 (@g, 20, 4, 20, 11, 5, 90.6, 54.40, 227, 1.4);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Train', 5, 13, 4, 2052);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 10, 14, 2, 62.4, 38.97, 139, 0.61),
 (@g, 2, 1, 10, 12, 9, 69.5, 29.06, 172, 0.72),
 (@g, 3, 1, 11, 13, 2, 68.4, 52.44, 164, 0.72),
 (@g, 13, 1, 10, 14, 8, 58.4, 50.96, 133, 0.58),
 (@g, 14, 1, 12, 10, 6, 68.5, 39.37, 159, 0.92),
 (@g, 10, 4, 13, 11, 4, 86.9, 34.42, 206, 1.03),
 (@g, 11, 4, 12, 12, 7, 69.3, 35.91, 175, 0.81),
 (@g, 12, 4, 12, 12, 6, 63.8, 52.42, 142, 0.78),
 (@g, 19, 4, 15, 10, 7, 82.6, 37.83, 212, 1.18),
 (@g, 20, 4, 16, 9, 3, 83.3, 33.58, 187, 1.33);

-- Siam Phoenix vs Chao Phraya Wolves
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 2, 3, 'BO3', 0, 2, 'finished', '2026-11-02 16:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Train', 9, 13, 3, 2222);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 13, 22, 9, 70.6, 57.17, 162, 0.6),
 (@g, 5, 2, 12, 17, 3, 57.2, 57.69, 139, 0.57),
 (@g, 6, 2, 14, 17, 2, 69.3, 45.80, 155, 0.71),
 (@g, 15, 2, 11, 21, 2, 59.8, 56.64, 142, 0.49),
 (@g, 16, 2, 13, 17, 8, 58.4, 30.82, 145, 0.61),
 (@g, 7, 3, 15, 15, 1, 66.0, 26.90, 164, 0.79),
 (@g, 8, 3, 16, 13, 8, 82.3, 28.33, 199, 1.03),
 (@g, 9, 3, 20, 10, 3, 88.2, 45.46, 209, 1.49),
 (@g, 17, 3, 22, 12, 8, 112.1, 33.08, 261, 1.56),
 (@g, 18, 3, 17, 12, 1, 87.9, 53.01, 228, 1.17);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Dust2', 4, 13, 3, 1717);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 9, 13, 8, 63.3, 39.34, 155, 0.6),
 (@g, 5, 2, 8, 12, 3, 45.2, 43.72, 104, 0.47),
 (@g, 6, 2, 12, 13, 9, 66.7, 59.74, 158, 0.75),
 (@g, 15, 2, 9, 16, 8, 66.3, 48.65, 148, 0.55),
 (@g, 16, 2, 8, 14, 6, 49.6, 44.07, 122, 0.44),
 (@g, 7, 3, 12, 12, 9, 79.4, 40.21, 193, 0.88),
 (@g, 8, 3, 15, 10, 7, 84.7, 28.11, 214, 1.19),
 (@g, 9, 3, 17, 9, 1, 99.9, 33.94, 254, 1.5),
 (@g, 17, 3, 16, 8, 5, 103.9, 57.61, 251, 1.59),
 (@g, 18, 3, 12, 10, 3, 78.1, 31.29, 191, 0.98);

-- Bangkadi Blaze vs Nonthaburi Owls
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 5, 8, 'BO3', 1, 2, 'finished', '2026-11-02 18:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Train', 5, 13, 8, 2160);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 21, 5, 14, 13, 9, 83.5, 48.10, 192, 0.95),
 (@g, 22, 5, 10, 12, 7, 69.8, 31.30, 164, 0.72),
 (@g, 23, 5, 7, 17, 1, 43.0, 52.62, 112, 0.4),
 (@g, 24, 5, 13, 15, 7, 81.8, 33.56, 204, 0.82),
 (@g, 25, 5, 11, 10, 1, 72.5, 40.34, 188, 0.89),
 (@g, 36, 8, 12, 10, 5, 73.4, 45.53, 166, 0.95),
 (@g, 37, 8, 14, 10, 7, 76.3, 33.27, 179, 1.08),
 (@g, 38, 8, 12, 12, 6, 75.3, 41.51, 167, 0.85),
 (@g, 39, 8, 14, 9, 2, 90.8, 57.50, 212, 1.26),
 (@g, 40, 8, 13, 11, 9, 81.0, 32.33, 194, 0.99);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 13, 7, 5, 2260);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 21, 5, 21, 9, 7, 117.9, 26.67, 299, 1.87),
 (@g, 22, 5, 16, 12, 1, 86.5, 47.96, 217, 1.11),
 (@g, 23, 5, 15, 13, 9, 90.4, 56.79, 216, 1.04),
 (@g, 24, 5, 15, 11, 4, 74.0, 53.01, 167, 1.04),
 (@g, 25, 5, 19, 10, 1, 104.3, 39.78, 268, 1.54),
 (@g, 36, 8, 14, 15, 7, 83.7, 51.41, 217, 0.87),
 (@g, 37, 8, 13, 17, 9, 62.4, 48.44, 162, 0.64),
 (@g, 38, 8, 12, 15, 4, 67.8, 50.93, 175, 0.69),
 (@g, 39, 8, 12, 14, 1, 69.6, 46.51, 185, 0.74),
 (@g, 40, 8, 12, 17, 8, 65.8, 28.54, 146, 0.63);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Mirage', 4, 13, 8, 1768);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 21, 5, 11, 10, 4, 61.8, 35.67, 137, 0.82),
 (@g, 22, 5, 11, 14, 3, 64.8, 35.25, 155, 0.66),
 (@g, 23, 5, 9, 15, 2, 44.9, 37.67, 95, 0.43),
 (@g, 24, 5, 9, 12, 6, 59.7, 57.96, 142, 0.61),
 (@g, 25, 5, 11, 12, 5, 78.5, 51.69, 198, 0.83),
 (@g, 36, 8, 12, 10, 5, 84.4, 57.37, 206, 1.02),
 (@g, 37, 8, 12, 10, 7, 74.8, 28.56, 198, 0.96),
 (@g, 38, 8, 12, 11, 4, 79.8, 31.35, 184, 0.93),
 (@g, 39, 8, 16, 9, 7, 99.6, 52.96, 243, 1.44),
 (@g, 40, 8, 13, 11, 8, 78.5, 28.77, 181, 0.97);

-- Pathum Panthers vs Ayutthaya Archers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 6, 7, 'BO3', 2, 0, 'finished', '2026-11-02 20:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Inferno', 16, 14, 6, 3480);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 26, 6, 22, 17, 7, 78.2, 51.70, 186, 1.03),
 (@g, 27, 6, 25, 16, 1, 94.1, 42.66, 241, 1.29),
 (@g, 28, 6, 26, 16, 9, 85.6, 36.91, 211, 1.26),
 (@g, 29, 6, 20, 22, 3, 66.5, 31.45, 178, 0.74),
 (@g, 30, 6, 19, 17, 3, 63.3, 44.29, 170, 0.84),
 (@g, 31, 7, 20, 25, 2, 68.9, 40.27, 180, 0.7),
 (@g, 32, 7, 15, 25, 6, 54.4, 33.69, 145, 0.49),
 (@g, 33, 7, 18, 22, 8, 61.7, 56.41, 160, 0.66),
 (@g, 34, 7, 20, 23, 7, 75.7, 35.49, 188, 0.78),
 (@g, 35, 7, 17, 18, 3, 54.6, 28.60, 133, 0.68);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Dust2', 13, 3, 6, 1808);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 26, 6, 9, 10, 3, 68.7, 59.09, 165, 0.75),
 (@g, 27, 6, 11, 10, 6, 65.8, 51.78, 158, 0.84),
 (@g, 28, 6, 11, 10, 4, 79.3, 52.20, 210, 0.93),
 (@g, 29, 6, 11, 11, 4, 67.5, 57.56, 155, 0.8),
 (@g, 30, 6, 10, 9, 3, 66.7, 43.43, 164, 0.86),
 (@g, 31, 7, 10, 12, 6, 70.5, 48.30, 177, 0.73),
 (@g, 32, 7, 8, 12, 1, 46.6, 29.47, 113, 0.48),
 (@g, 33, 7, 11, 13, 2, 77.0, 57.30, 194, 0.78),
 (@g, 34, 7, 9, 12, 6, 64.5, 34.39, 165, 0.64),
 (@g, 35, 7, 10, 11, 5, 70.2, 37.45, 161, 0.77);

-- Bangkok Tigers vs Bangkadi Blaze
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 1, 5, 'BO3', 0, 2, 'finished', '2026-11-04 14:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 4, 13, 5, 1819);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 10, 16, 3, 62.0, 56.43, 142, 0.56),
 (@g, 2, 1, 8, 15, 5, 62.2, 45.44, 154, 0.51),
 (@g, 3, 1, 14, 12, 3, 83.2, 25.04, 199, 1.0),
 (@g, 13, 1, 10, 12, 1, 69.2, 27.63, 166, 0.72),
 (@g, 14, 1, 12, 9, 3, 76.0, 42.52, 192, 1.04),
 (@g, 21, 5, 16, 8, 4, 95.3, 51.93, 237, 1.54),
 (@g, 22, 5, 12, 10, 4, 77.8, 54.25, 191, 0.98),
 (@g, 23, 5, 10, 11, 1, 69.9, 48.12, 186, 0.77),
 (@g, 24, 5, 12, 11, 9, 76.8, 31.98, 197, 0.91),
 (@g, 25, 5, 15, 7, 1, 88.2, 51.68, 214, 1.57);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Inferno', 10, 13, 5, 2760);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 14, 20, 5, 64.4, 50.43, 150, 0.61),
 (@g, 2, 1, 13, 17, 4, 56.6, 55.67, 121, 0.6),
 (@g, 3, 1, 15, 15, 1, 66.6, 36.44, 153, 0.79),
 (@g, 13, 1, 13, 17, 6, 53.2, 58.11, 125, 0.58),
 (@g, 14, 1, 17, 14, 5, 77.9, 58.72, 199, 0.99),
 (@g, 21, 5, 18, 13, 7, 78.8, 36.73, 180, 1.09),
 (@g, 22, 5, 17, 14, 5, 69.7, 57.71, 169, 0.93),
 (@g, 23, 5, 13, 16, 1, 67.9, 33.73, 159, 0.7),
 (@g, 24, 5, 16, 12, 5, 67.7, 52.59, 152, 0.98),
 (@g, 25, 5, 17, 12, 8, 82.4, 52.02, 198, 1.13);

-- Siam Phoenix vs Pathum Panthers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 2, 6, 'BO3', 2, 0, 'finished', '2026-11-04 16:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Train', 13, 3, 2, 1808);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 10, 10, 7, 60.5, 34.25, 165, 0.75),
 (@g, 5, 2, 13, 10, 3, 95.1, 45.05, 246, 1.15),
 (@g, 6, 2, 12, 8, 6, 69.4, 39.85, 172, 1.09),
 (@g, 15, 2, 12, 10, 7, 80.9, 35.33, 206, 1.0),
 (@g, 16, 2, 14, 9, 1, 97.8, 26.51, 235, 1.31),
 (@g, 26, 6, 10, 12, 8, 65.6, 47.84, 149, 0.7),
 (@g, 27, 6, 8, 12, 9, 50.0, 39.04, 120, 0.5),
 (@g, 28, 6, 12, 11, 1, 78.3, 52.53, 184, 0.92),
 (@g, 29, 6, 8, 15, 6, 56.5, 29.82, 142, 0.47),
 (@g, 30, 6, 9, 11, 9, 64.4, 59.39, 161, 0.68);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Dust2', 13, 7, 2, 2100);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 11, 14, 9, 55.2, 31.34, 121, 0.6),
 (@g, 5, 2, 14, 11, 6, 66.2, 52.76, 149, 0.94),
 (@g, 6, 2, 17, 12, 7, 84.1, 40.78, 218, 1.14),
 (@g, 15, 2, 16, 12, 5, 87.4, 38.05, 197, 1.12),
 (@g, 16, 2, 16, 11, 3, 85.9, 47.04, 195, 1.17),
 (@g, 26, 6, 10, 16, 6, 59.2, 45.69, 160, 0.54),
 (@g, 27, 6, 12, 15, 7, 65.8, 53.46, 176, 0.68),
 (@g, 28, 6, 13, 16, 3, 75.8, 52.61, 188, 0.75),
 (@g, 29, 6, 9, 14, 8, 48.4, 44.97, 129, 0.48),
 (@g, 30, 6, 10, 15, 4, 50.7, 41.92, 111, 0.5);

-- Chao Phraya Wolves vs Ayutthaya Archers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 3, 7, 'BO3', 2, 0, 'finished', '2026-11-04 18:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 13, 3, 3, 1824);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 7, 3, 12, 10, 7, 70.9, 33.06, 177, 0.93),
 (@g, 8, 3, 14, 10, 3, 103.1, 30.41, 249, 1.26),
 (@g, 9, 3, 15, 9, 8, 103.7, 37.12, 255, 1.41),
 (@g, 17, 3, 14, 8, 5, 92.9, 58.00, 213, 1.38),
 (@g, 18, 3, 13, 10, 5, 92.1, 25.14, 220, 1.13),
 (@g, 31, 7, 10, 12, 8, 66.4, 58.42, 163, 0.7),
 (@g, 32, 7, 9, 13, 5, 65.0, 29.54, 153, 0.61),
 (@g, 33, 7, 10, 14, 4, 61.1, 35.32, 145, 0.6),
 (@g, 34, 7, 8, 12, 7, 53.0, 55.17, 117, 0.52),
 (@g, 35, 7, 11, 11, 5, 80.1, 38.78, 209, 0.88);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Nuke', 13, 11, 3, 2688);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 7, 3, 20, 16, 4, 92.7, 32.90, 226, 1.11),
 (@g, 8, 3, 20, 11, 7, 89.6, 52.08, 223, 1.4),
 (@g, 9, 3, 19, 12, 1, 88.5, 58.29, 230, 1.26),
 (@g, 17, 3, 20, 12, 7, 95.5, 58.84, 224, 1.35),
 (@g, 18, 3, 21, 14, 7, 87.6, 47.59, 211, 1.21),
 (@g, 31, 7, 15, 19, 7, 66.5, 32.32, 155, 0.68),
 (@g, 32, 7, 15, 20, 8, 65.0, 40.89, 149, 0.65),
 (@g, 33, 7, 15, 17, 8, 69.0, 27.13, 152, 0.75),
 (@g, 34, 7, 14, 20, 8, 70.1, 43.15, 158, 0.65),
 (@g, 35, 7, 15, 18, 9, 58.9, 59.44, 139, 0.65);

-- Rangsit Rockets vs Nonthaburi Owls
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 4, 8, 'BO3', 2, 0, 'finished', '2026-11-04 20:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Inferno', 13, 5, 4, 2160);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 12, 10, 6, 72.3, 36.30, 192, 0.94),
 (@g, 11, 4, 13, 14, 5, 77.6, 35.03, 185, 0.83),
 (@g, 12, 4, 14, 11, 4, 80.6, 28.50, 194, 1.04),
 (@g, 19, 4, 12, 10, 6, 74.1, 49.64, 168, 0.95),
 (@g, 20, 4, 14, 11, 9, 81.2, 52.89, 210, 1.04),
 (@g, 36, 8, 13, 16, 9, 65.9, 27.66, 160, 0.69),
 (@g, 37, 8, 12, 14, 4, 74.8, 46.93, 172, 0.77),
 (@g, 38, 8, 10, 16, 8, 64.1, 42.26, 155, 0.57),
 (@g, 39, 8, 10, 11, 1, 54.2, 58.24, 143, 0.66),
 (@g, 40, 8, 10, 14, 8, 67.6, 57.16, 163, 0.64);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Anubis', 13, 3, 4, 1616);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 12, 11, 6, 79.9, 26.82, 198, 0.93),
 (@g, 11, 4, 11, 11, 7, 72.3, 27.47, 183, 0.83),
 (@g, 12, 4, 10, 10, 9, 72.7, 41.56, 184, 0.83),
 (@g, 19, 4, 14, 10, 9, 98.7, 54.72, 234, 1.23),
 (@g, 20, 4, 14, 8, 4, 84.5, 47.69, 191, 1.33),
 (@g, 36, 8, 11, 13, 2, 80.6, 38.77, 205, 0.8),
 (@g, 37, 8, 11, 11, 6, 79.9, 25.32, 186, 0.88),
 (@g, 38, 8, 8, 12, 9, 61.2, 55.63, 145, 0.57),
 (@g, 39, 8, 11, 10, 5, 76.9, 38.89, 196, 0.92),
 (@g, 40, 8, 12, 10, 1, 73.0, 28.29, 190, 0.95);

-- Bangkok Tigers vs Pathum Panthers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 1, 6, 'BO3', 1, 2, 'finished', '2026-11-06 14:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Nuke', 13, 4, 1, 1972);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 13, 12, 9, 82.4, 55.23, 212, 0.95),
 (@g, 2, 1, 11, 10, 8, 75.5, 25.38, 174, 0.91),
 (@g, 3, 1, 16, 8, 7, 95.7, 59.97, 246, 1.54),
 (@g, 13, 1, 12, 12, 5, 79.1, 51.90, 185, 0.88),
 (@g, 14, 1, 13, 8, 2, 87.3, 50.83, 211, 1.28),
 (@g, 26, 6, 11, 16, 7, 75.7, 57.68, 169, 0.68),
 (@g, 27, 6, 9, 13, 6, 61.2, 32.76, 146, 0.59),
 (@g, 28, 6, 11, 13, 6, 63.4, 30.98, 166, 0.69),
 (@g, 29, 6, 10, 14, 7, 65.1, 58.46, 169, 0.63),
 (@g, 30, 6, 9, 13, 8, 53.9, 30.58, 127, 0.54);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Anubis', 9, 13, 6, 2376);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 10, 17, 3, 51.5, 44.56, 133, 0.47),
 (@g, 2, 1, 12, 15, 6, 68.0, 51.12, 183, 0.69),
 (@g, 3, 1, 13, 15, 1, 57.8, 32.89, 146, 0.66),
 (@g, 13, 1, 12, 19, 6, 59.9, 41.99, 133, 0.55),
 (@g, 14, 1, 13, 14, 8, 69.1, 41.68, 180, 0.77),
 (@g, 26, 6, 16, 13, 6, 86.6, 58.16, 215, 1.05),
 (@g, 27, 6, 15, 13, 4, 66.9, 47.26, 161, 0.88),
 (@g, 28, 6, 14, 12, 6, 67.4, 56.28, 154, 0.89),
 (@g, 29, 6, 18, 15, 1, 92.0, 51.37, 239, 1.07),
 (@g, 30, 6, 16, 12, 4, 88.1, 38.08, 225, 1.12);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Mirage', 4, 13, 6, 1836);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 10, 13, 4, 63.8, 43.90, 142, 0.65),
 (@g, 2, 1, 11, 13, 8, 68.1, 57.26, 175, 0.72),
 (@g, 3, 1, 11, 11, 8, 67.7, 27.73, 164, 0.8),
 (@g, 13, 1, 9, 13, 7, 50.6, 49.11, 113, 0.52),
 (@g, 14, 1, 12, 12, 9, 83.9, 51.41, 209, 0.91),
 (@g, 26, 6, 13, 12, 3, 83.3, 48.05, 219, 0.95),
 (@g, 27, 6, 13, 10, 8, 81.9, 59.44, 193, 1.06),
 (@g, 28, 6, 12, 9, 2, 74.8, 42.80, 185, 1.03),
 (@g, 29, 6, 11, 10, 5, 72.5, 37.23, 172, 0.89),
 (@g, 30, 6, 15, 11, 3, 94.8, 43.26, 225, 1.18);

-- Siam Phoenix vs Bangkadi Blaze
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 2, 5, 'BO3', 2, 0, 'finished', '2026-11-06 16:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Train', 13, 11, 2, 2520);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 18, 18, 2, 87.4, 39.59, 197, 0.93),
 (@g, 5, 2, 17, 14, 1, 73.5, 48.22, 195, 0.96),
 (@g, 6, 2, 16, 12, 6, 72.5, 34.95, 188, 1.02),
 (@g, 15, 2, 14, 17, 6, 70.5, 34.31, 180, 0.72),
 (@g, 16, 2, 16, 15, 1, 75.5, 30.06, 174, 0.89),
 (@g, 21, 5, 19, 16, 7, 85.6, 42.85, 196, 1.02),
 (@g, 22, 5, 16, 16, 5, 80.2, 44.61, 187, 0.88),
 (@g, 23, 5, 11, 20, 2, 48.1, 31.67, 103, 0.42),
 (@g, 24, 5, 13, 17, 4, 49.2, 30.87, 110, 0.55),
 (@g, 25, 5, 20, 14, 8, 84.3, 40.68, 194, 1.15);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 16, 14, 2, 3450);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 24, 21, 5, 93.3, 27.09, 213, 1.05),
 (@g, 5, 2, 18, 19, 6, 59.8, 49.54, 133, 0.72),
 (@g, 6, 2, 28, 17, 1, 91.8, 31.09, 238, 1.32),
 (@g, 15, 2, 24, 23, 8, 84.3, 39.73, 194, 0.94),
 (@g, 16, 2, 21, 21, 5, 79.5, 52.09, 195, 0.88),
 (@g, 21, 5, 22, 19, 7, 79.6, 53.33, 200, 0.97),
 (@g, 22, 5, 16, 20, 2, 63.4, 39.14, 155, 0.66),
 (@g, 23, 5, 17, 23, 7, 54.0, 52.33, 147, 0.57),
 (@g, 24, 5, 16, 21, 2, 58.5, 59.35, 126, 0.61),
 (@g, 25, 5, 22, 18, 1, 80.7, 36.17, 211, 1.01);

-- Chao Phraya Wolves vs Nonthaburi Owls
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 3, 8, 'BO3', 2, 0, 'finished', '2026-11-06 18:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Dust2', 13, 3, 3, 1760);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 7, 3, 11, 9, 2, 68.3, 42.15, 174, 0.93),
 (@g, 8, 3, 13, 9, 9, 85.8, 30.89, 224, 1.17),
 (@g, 9, 3, 16, 7, 6, 111.6, 50.64, 270, 1.8),
 (@g, 17, 3, 12, 8, 4, 75.8, 29.09, 179, 1.13),
 (@g, 18, 3, 13, 11, 3, 81.4, 52.12, 200, 0.99),
 (@g, 36, 8, 11, 12, 7, 67.2, 38.31, 166, 0.75),
 (@g, 37, 8, 10, 11, 1, 69.8, 36.88, 179, 0.77),
 (@g, 38, 8, 8, 14, 4, 46.4, 25.11, 110, 0.42),
 (@g, 39, 8, 11, 10, 3, 81.0, 43.52, 199, 0.95),
 (@g, 40, 8, 11, 12, 9, 75.7, 35.26, 167, 0.81);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Nuke', 13, 11, 3, 2688);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 7, 3, 20, 16, 9, 87.1, 53.65, 216, 1.07),
 (@g, 8, 3, 23, 14, 2, 106.7, 53.21, 265, 1.41),
 (@g, 9, 3, 19, 11, 4, 82.2, 45.24, 216, 1.3),
 (@g, 17, 3, 21, 11, 5, 100.0, 26.45, 229, 1.52),
 (@g, 18, 3, 19, 16, 8, 86.1, 49.46, 206, 1.03),
 (@g, 36, 8, 17, 16, 6, 70.3, 47.24, 186, 0.85),
 (@g, 37, 8, 16, 20, 6, 75.7, 34.69, 195, 0.74),
 (@g, 38, 8, 17, 20, 7, 75.0, 55.57, 175, 0.77),
 (@g, 39, 8, 18, 18, 4, 83.3, 40.65, 185, 0.91),
 (@g, 40, 8, 18, 17, 9, 75.0, 51.86, 168, 0.88);

-- Rangsit Rockets vs Ayutthaya Archers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 4, 7, 'BO3', 2, 1, 'finished', '2026-11-06 20:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Mirage', 16, 14, 4, 3420);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 23, 18, 2, 78.2, 26.80, 195, 1.02),
 (@g, 11, 4, 21, 20, 7, 66.5, 54.75, 153, 0.82),
 (@g, 12, 4, 19, 17, 3, 75.1, 28.87, 169, 0.92),
 (@g, 19, 4, 23, 20, 1, 75.0, 32.00, 176, 0.93),
 (@g, 20, 4, 22, 17, 7, 75.1, 59.59, 186, 1.01),
 (@g, 31, 7, 20, 24, 6, 63.7, 25.98, 151, 0.68),
 (@g, 32, 7, 20, 26, 6, 66.2, 44.89, 168, 0.66),
 (@g, 33, 7, 20, 23, 8, 70.6, 29.66, 188, 0.75),
 (@g, 34, 7, 14, 22, 1, 58.2, 54.71, 132, 0.54),
 (@g, 35, 7, 17, 18, 2, 69.6, 59.45, 158, 0.78);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Inferno', 14, 16, 7, 3210);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 18, 21, 6, 70.3, 29.84, 169, 0.74),
 (@g, 11, 4, 18, 29, 4, 66.8, 43.16, 174, 0.59),
 (@g, 12, 4, 19, 20, 5, 71.7, 37.84, 172, 0.8),
 (@g, 19, 4, 19, 25, 5, 65.1, 53.65, 142, 0.65),
 (@g, 20, 4, 19, 22, 3, 61.4, 51.57, 139, 0.68),
 (@g, 31, 7, 27, 20, 8, 102.6, 48.97, 242, 1.23),
 (@g, 32, 7, 22, 21, 9, 77.9, 39.96, 204, 0.9),
 (@g, 33, 7, 24, 19, 9, 85.6, 58.33, 196, 1.07),
 (@g, 34, 7, 19, 19, 2, 67.0, 31.62, 147, 0.8),
 (@g, 35, 7, 31, 15, 5, 114.1, 59.09, 259, 1.7);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 13, 7, 4, 2380);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 17, 11, 5, 100.3, 55.07, 242, 1.32),
 (@g, 11, 4, 11, 12, 2, 55.4, 50.76, 150, 0.67),
 (@g, 12, 4, 14, 12, 6, 85.0, 33.64, 210, 1.01),
 (@g, 19, 4, 17, 13, 4, 97.8, 51.52, 241, 1.17),
 (@g, 20, 4, 17, 9, 6, 83.2, 26.39, 186, 1.39),
 (@g, 31, 7, 12, 14, 8, 66.3, 47.66, 171, 0.71),
 (@g, 32, 7, 13, 19, 4, 75.1, 39.88, 174, 0.68),
 (@g, 33, 7, 11, 17, 8, 58.9, 47.43, 143, 0.55),
 (@g, 34, 7, 11, 17, 2, 55.2, 44.96, 132, 0.52),
 (@g, 35, 7, 15, 13, 9, 87.7, 58.23, 224, 1.02);

-- Bangkadi Blaze vs Ayutthaya Archers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 5, 7, 'BO3', 2, 1, 'finished', '2026-11-08 14:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Anubis', 13, 3, 5, 1616);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 21, 5, 15, 8, 3, 89.0, 43.12, 224, 1.42),
 (@g, 22, 5, 10, 9, 5, 70.2, 37.01, 180, 0.88),
 (@g, 23, 5, 10, 10, 4, 74.6, 42.34, 167, 0.85),
 (@g, 24, 5, 14, 10, 5, 99.9, 29.84, 237, 1.24),
 (@g, 25, 5, 14, 8, 2, 85.3, 46.10, 200, 1.33),
 (@g, 31, 7, 8, 12, 8, 47.9, 42.52, 103, 0.49),
 (@g, 32, 7, 8, 14, 6, 55.0, 31.05, 129, 0.48),
 (@g, 33, 7, 10, 11, 9, 57.0, 48.32, 150, 0.68),
 (@g, 34, 7, 9, 12, 4, 66.9, 39.53, 164, 0.66),
 (@g, 35, 7, 13, 12, 4, 93.8, 28.33, 234, 1.02);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Nuke', 14, 16, 7, 3120);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 21, 5, 22, 18, 6, 72.5, 59.45, 180, 0.96),
 (@g, 22, 5, 20, 20, 4, 77.3, 52.19, 195, 0.87),
 (@g, 23, 5, 15, 29, 7, 50.8, 27.34, 137, 0.42),
 (@g, 24, 5, 19, 24, 1, 60.7, 51.20, 161, 0.64),
 (@g, 25, 5, 25, 21, 2, 82.8, 38.67, 184, 1.01),
 (@g, 31, 7, 23, 16, 2, 83.3, 38.15, 203, 1.15),
 (@g, 32, 7, 18, 18, 2, 62.6, 50.95, 143, 0.77),
 (@g, 33, 7, 18, 19, 9, 62.1, 58.30, 153, 0.74),
 (@g, 34, 7, 22, 20, 1, 80.9, 28.00, 183, 0.94),
 (@g, 35, 7, 23, 17, 5, 74.8, 38.88, 199, 1.04);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Train', 13, 10, 5, 2553);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 21, 5, 21, 11, 6, 105.1, 51.02, 249, 1.55),
 (@g, 22, 5, 19, 14, 8, 95.4, 44.97, 217, 1.18),
 (@g, 23, 5, 18, 15, 8, 77.3, 44.15, 185, 0.98),
 (@g, 24, 5, 17, 16, 6, 81.2, 26.62, 184, 0.93),
 (@g, 25, 5, 19, 10, 6, 84.0, 34.38, 212, 1.41),
 (@g, 31, 7, 17, 18, 4, 82.7, 59.94, 196, 0.87),
 (@g, 32, 7, 11, 16, 8, 44.6, 31.79, 119, 0.48),
 (@g, 33, 7, 14, 17, 8, 67.2, 33.81, 158, 0.7),
 (@g, 34, 7, 14, 16, 5, 66.4, 56.63, 170, 0.72),
 (@g, 35, 7, 15, 16, 8, 65.7, 49.55, 149, 0.75);

-- Pathum Panthers vs Nonthaburi Owls
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 6, 8, 'BO3', 0, 1, 'live', '2026-11-08 16:00:00', NULL, NULL);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Nuke', 11, 13, 8, 2520);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 26, 6, 14, 18, 4, 61.3, 46.88, 164, 0.64),
 (@g, 27, 6, 13, 16, 3, 50.1, 37.86, 110, 0.58),
 (@g, 28, 6, 16, 19, 9, 62.5, 27.13, 167, 0.68),
 (@g, 29, 6, 15, 22, 8, 70.1, 39.03, 180, 0.64),
 (@g, 30, 6, 16, 19, 6, 71.0, 40.78, 156, 0.74),
 (@g, 36, 8, 21, 16, 9, 85.7, 59.14, 204, 1.09),
 (@g, 37, 8, 18, 13, 3, 83.6, 55.83, 195, 1.12),
 (@g, 38, 8, 21, 16, 4, 84.1, 48.03, 217, 1.08),
 (@g, 39, 8, 21, 12, 2, 98.8, 30.30, 246, 1.42),
 (@g, 40, 8, 19, 12, 3, 81.3, 36.05, 207, 1.21);

-- Bangkok Tigers vs Ayutthaya Archers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 1, 7, 'BO3', 0, 0, 'scheduled', '2026-11-11 14:00:00', NULL, NULL);

-- Siam Phoenix vs Nonthaburi Owls
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 2, 8, 'BO3', 0, 0, 'scheduled', '2026-11-11 16:00:00', NULL, NULL);

-- Chao Phraya Wolves vs Bangkadi Blaze
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 3, 5, 'BO3', 0, 0, 'scheduled', '2026-11-11 18:00:00', NULL, NULL);

-- Rangsit Rockets vs Pathum Panthers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 4, 6, 'BO3', 0, 0, 'scheduled', '2026-11-11 20:00:00', NULL, NULL);

-- Bangkok Tigers vs Nonthaburi Owls
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 1, 8, 'BO3', 0, 0, 'scheduled', '2026-11-14 14:00:00', NULL, NULL);

-- Siam Phoenix vs Ayutthaya Archers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 2, 7, 'BO3', 0, 0, 'scheduled', '2026-11-14 16:00:00', NULL, NULL);

-- Chao Phraya Wolves vs Pathum Panthers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 3, 6, 'BO3', 0, 0, 'scheduled', '2026-11-14 18:00:00', NULL, NULL);

-- Rangsit Rockets vs Bangkadi Blaze
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (1, 4, 5, 'BO3', 0, 0, 'scheduled', '2026-11-14 20:00:00', NULL, NULL);

-- ---------- Rangsit Winter Clash : 8 teams, group stage to play ----------
UPDATE event_teams SET seed = '1' WHERE event_id = 2 AND team_id = 1;
UPDATE event_teams SET seed = '2' WHERE event_id = 2 AND team_id = 3;
INSERT INTO event_teams (event_id, team_id, seed, status) VALUES
 (2, 9, '3', 'active'), (2, 5, '4', 'active'), (2, 10, '5', 'active'),
 (2, 6, '6', 'active'), (2, 11, '7', 'active'), (2, 12, '8', 'active');
UPDATE events SET end_date = '2026-12-20' WHERE id = 2;

INSERT INTO matches (stage_id, team1_id, team2_id, format, status, scheduled_at) VALUES
 (3, 1, 12, 'BO3', 'scheduled', '2026-12-10 13:00:00'),
 (3, 3, 11, 'BO3', 'scheduled', '2026-12-10 15:00:00'),
 (3, 9, 6, 'BO3', 'scheduled', '2026-12-10 17:00:00'),
 (3, 5, 10, 'BO3', 'scheduled', '2026-12-10 19:00:00'),
 (3, 1, 11, 'BO3', 'scheduled', '2026-12-11 13:00:00'),
 (3, 12, 10, 'BO3', 'scheduled', '2026-12-11 15:00:00'),
 (3, 3, 6, 'BO3', 'scheduled', '2026-12-11 17:00:00'),
 (3, 9, 5, 'BO3', 'scheduled', '2026-12-11 19:00:00'),
 (3, 1, 10, 'BO3', 'scheduled', '2026-12-12 13:00:00'),
 (3, 11, 6, 'BO3', 'scheduled', '2026-12-12 15:00:00'),
 (3, 12, 5, 'BO3', 'scheduled', '2026-12-12 17:00:00'),
 (3, 3, 9, 'BO3', 'scheduled', '2026-12-12 19:00:00');

-- ---------- SIIT Freshy Cup 2026 : an event that is already over ----------
INSERT INTO events (id, name, start_date, end_date) VALUES (3, 'SIIT Freshy Cup 2026', '2026-08-15', '2026-08-16');
INSERT INTO event_stages (id, event_id, name, format) VALUES (4, 3, 'Playoffs', 'Single Elim');
INSERT INTO event_teams (event_id, team_id, seed, status) VALUES
 (3, 5, '1', 'active'), (3, 6, '2', 'active'), (3, 7, '3', 'active'), (3, 8, '4', 'active');

-- Bangkadi Blaze vs Nonthaburi Owls
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (4, 5, 8, 'BO3', 0, 2, 'finished', '2026-08-15 13:00:00', 1, 1);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Mirage', 4, 13, 8, 1921);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 21, 5, 13, 11, 8, 87.9, 45.53, 204, 1.04),
 (@g, 22, 5, 11, 11, 2, 66.2, 53.52, 168, 0.79),
 (@g, 23, 5, 9, 14, 5, 56.1, 59.96, 132, 0.53),
 (@g, 24, 5, 9, 14, 2, 63.7, 28.14, 157, 0.58),
 (@g, 25, 5, 11, 10, 5, 60.4, 49.88, 143, 0.81),
 (@g, 36, 8, 13, 10, 9, 78.2, 29.08, 190, 1.04),
 (@g, 37, 8, 14, 10, 8, 87.9, 43.36, 226, 1.16),
 (@g, 38, 8, 13, 12, 9, 80.8, 25.89, 187, 0.93),
 (@g, 39, 8, 12, 8, 9, 83.4, 28.59, 207, 1.18),
 (@g, 40, 8, 13, 10, 4, 88.3, 29.27, 221, 1.1);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Nuke', 11, 13, 8, 2760);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 21, 5, 18, 18, 9, 76.8, 39.07, 204, 0.86),
 (@g, 22, 5, 15, 19, 8, 70.9, 39.07, 162, 0.71),
 (@g, 23, 5, 14, 18, 3, 64.9, 45.90, 157, 0.66),
 (@g, 24, 5, 14, 19, 4, 59.0, 41.99, 144, 0.6),
 (@g, 25, 5, 19, 17, 9, 88.0, 26.18, 206, 1.0),
 (@g, 36, 8, 18, 16, 8, 82.8, 52.48, 202, 0.97),
 (@g, 37, 8, 18, 16, 7, 86.3, 41.77, 194, 0.99),
 (@g, 38, 8, 16, 15, 2, 65.8, 54.98, 148, 0.83),
 (@g, 39, 8, 24, 11, 8, 105.8, 57.63, 242, 1.71),
 (@g, 40, 8, 21, 13, 1, 97.1, 58.47, 241, 1.34);

-- Pathum Panthers vs Ayutthaya Archers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (4, 6, 7, 'BO3', 2, 1, 'finished', '2026-08-15 16:00:00', 1, 2);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Dust2', 13, 10, 6, 2507);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 26, 6, 14, 16, 3, 68.2, 57.03, 159, 0.74),
 (@g, 27, 6, 17, 15, 9, 85.3, 38.16, 223, 0.99),
 (@g, 28, 6, 17, 11, 6, 83.4, 57.71, 218, 1.21),
 (@g, 29, 6, 13, 15, 5, 60.1, 56.99, 147, 0.68),
 (@g, 30, 6, 18, 14, 3, 75.7, 43.19, 182, 1.01),
 (@g, 31, 7, 13, 17, 2, 63.3, 26.20, 160, 0.64),
 (@g, 32, 7, 11, 20, 1, 50.5, 51.41, 113, 0.44),
 (@g, 33, 7, 14, 20, 3, 69.1, 32.66, 182, 0.65),
 (@g, 34, 7, 16, 16, 3, 71.1, 39.89, 170, 0.82),
 (@g, 35, 7, 13, 14, 6, 56.0, 41.24, 154, 0.68);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Nuke', 11, 13, 7, 2712);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 26, 6, 12, 18, 9, 54.2, 29.20, 143, 0.53),
 (@g, 27, 6, 16, 20, 4, 67.9, 58.38, 179, 0.69),
 (@g, 28, 6, 16, 17, 3, 78.7, 37.32, 179, 0.84),
 (@g, 29, 6, 14, 20, 9, 55.5, 46.73, 128, 0.56),
 (@g, 30, 6, 16, 19, 5, 73.1, 48.46, 165, 0.75),
 (@g, 31, 7, 21, 12, 7, 88.2, 48.96, 223, 1.35),
 (@g, 32, 7, 18, 14, 2, 81.4, 34.69, 210, 1.05),
 (@g, 33, 7, 16, 14, 5, 67.1, 25.49, 176, 0.88),
 (@g, 34, 7, 21, 13, 1, 85.1, 33.23, 200, 1.26),
 (@g, 35, 7, 18, 13, 6, 75.7, 40.96, 189, 1.07);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Inferno', 13, 11, 6, 2856);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 26, 6, 14, 15, 4, 63.4, 39.91, 161, 0.74),
 (@g, 27, 6, 16, 14, 9, 73.5, 57.33, 175, 0.92),
 (@g, 28, 6, 22, 13, 7, 106.2, 34.85, 251, 1.44),
 (@g, 29, 6, 18, 17, 2, 78.1, 39.58, 193, 0.9),
 (@g, 30, 6, 15, 16, 4, 68.4, 50.26, 153, 0.77),
 (@g, 31, 7, 16, 15, 3, 70.3, 45.89, 188, 0.86),
 (@g, 32, 7, 12, 19, 3, 51.7, 38.44, 117, 0.49),
 (@g, 33, 7, 13, 17, 3, 53.8, 25.99, 139, 0.58),
 (@g, 34, 7, 14, 19, 5, 69.4, 32.99, 152, 0.67),
 (@g, 35, 7, 17, 15, 6, 68.9, 46.94, 153, 0.88);

-- Nonthaburi Owls vs Pathum Panthers
INSERT INTO matches (stage_id, team1_id, team2_id, format, team1_score, team2_score, status, scheduled_at, bracket_round, bracket_slot) VALUES
 (4, 8, 6, 'BO3', 0, 2, 'finished', '2026-08-16 15:00:00', 2, 1);
SET @m = LAST_INSERT_ID();
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Inferno', 11, 13, 6, 2640);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 36, 8, 12, 20, 4, 52.0, 58.96, 134, 0.48),
 (@g, 37, 8, 17, 20, 7, 77.3, 37.60, 198, 0.78),
 (@g, 38, 8, 14, 18, 4, 61.1, 41.07, 148, 0.64),
 (@g, 39, 8, 18, 18, 5, 73.7, 46.98, 167, 0.84),
 (@g, 40, 8, 17, 20, 9, 79.2, 52.84, 197, 0.8),
 (@g, 26, 6, 14, 15, 5, 56.6, 50.88, 156, 0.69),
 (@g, 27, 6, 15, 13, 5, 68.2, 58.44, 162, 0.89),
 (@g, 28, 6, 23, 14, 3, 108.3, 28.67, 250, 1.43),
 (@g, 29, 6, 16, 16, 5, 63.5, 45.75, 165, 0.77),
 (@g, 30, 6, 16, 13, 9, 68.1, 29.69, 162, 0.93);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Anubis', 11, 13, 6, 2880);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 36, 8, 12, 19, 8, 59.3, 37.45, 154, 0.54),
 (@g, 37, 8, 16, 20, 9, 65.4, 43.07, 148, 0.68),
 (@g, 38, 8, 14, 17, 2, 63.1, 55.88, 159, 0.67),
 (@g, 39, 8, 13, 16, 6, 53.2, 43.62, 134, 0.6),
 (@g, 40, 8, 13, 16, 6, 58.6, 55.59, 151, 0.64),
 (@g, 26, 6, 16, 16, 2, 69.2, 56.83, 155, 0.81),
 (@g, 27, 6, 19, 15, 8, 90.7, 37.08, 205, 1.1),
 (@g, 28, 6, 23, 15, 5, 96.1, 48.17, 222, 1.28),
 (@g, 29, 6, 16, 16, 6, 80.4, 50.33, 208, 0.89),
 (@g, 30, 6, 18, 13, 8, 74.8, 49.12, 177, 1.06);

-- ---------- maps + stats for the 3 playoff matches already played (from 02) ----------
-- Bangkok Tigers 2 : 0 Nonthaburi Owls
SET @m = (SELECT id FROM matches WHERE stage_id = 2 AND bracket_round = 1 AND bracket_slot = 1);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 13, 7, 1, 2300);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 15, 15, 8, 87.2, 42.94, 212, 0.93),
 (@g, 2, 1, 13, 11, 6, 77.3, 39.99, 176, 0.97),
 (@g, 3, 1, 19, 12, 1, 99.5, 59.84, 251, 1.33),
 (@g, 13, 1, 15, 12, 6, 78.1, 49.29, 195, 1.01),
 (@g, 14, 1, 21, 9, 2, 105.9, 57.48, 255, 1.79),
 (@g, 36, 8, 12, 15, 8, 58.7, 48.28, 142, 0.63),
 (@g, 37, 8, 14, 13, 4, 67.2, 58.91, 178, 0.84),
 (@g, 38, 8, 13, 17, 2, 61.3, 41.67, 161, 0.63),
 (@g, 39, 8, 12, 15, 9, 60.7, 37.78, 146, 0.64),
 (@g, 40, 8, 12, 17, 7, 58.2, 54.19, 130, 0.58);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Dust2', 13, 10, 1, 2300);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 1, 1, 15, 16, 9, 66.7, 46.31, 165, 0.76),
 (@g, 2, 1, 18, 13, 3, 83.7, 54.18, 198, 1.12),
 (@g, 3, 1, 22, 14, 4, 93.8, 27.30, 239, 1.29),
 (@g, 13, 1, 19, 13, 1, 92.3, 56.45, 240, 1.22),
 (@g, 14, 1, 20, 13, 1, 99.3, 42.18, 236, 1.31),
 (@g, 36, 8, 12, 20, 3, 58.4, 40.37, 139, 0.52),
 (@g, 37, 8, 15, 15, 5, 62.4, 34.03, 145, 0.77),
 (@g, 38, 8, 13, 16, 2, 66.6, 47.59, 150, 0.69),
 (@g, 39, 8, 13, 17, 1, 56.5, 58.56, 139, 0.6),
 (@g, 40, 8, 15, 15, 4, 78.5, 37.80, 179, 0.87);
-- Rangsit Rockets 2 : 1 Bangkadi Blaze
SET @m = (SELECT id FROM matches WHERE stage_id = 2 AND bracket_round = 1 AND bracket_slot = 2);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Ancient', 13, 11, 4, 2832);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 16, 16, 1, 68.0, 29.41, 173, 0.8),
 (@g, 11, 4, 14, 16, 4, 70.0, 45.45, 162, 0.75),
 (@g, 12, 4, 18, 16, 3, 72.8, 28.32, 163, 0.9),
 (@g, 19, 4, 15, 14, 3, 57.4, 29.17, 133, 0.77),
 (@g, 20, 4, 19, 14, 7, 84.8, 32.69, 194, 1.11),
 (@g, 21, 5, 15, 15, 9, 70.3, 46.14, 171, 0.82),
 (@g, 22, 5, 16, 16, 1, 68.4, 55.26, 163, 0.81),
 (@g, 23, 5, 13, 24, 4, 51.9, 49.39, 121, 0.44),
 (@g, 24, 5, 12, 18, 5, 55.5, 59.67, 147, 0.54),
 (@g, 25, 5, 19, 15, 2, 85.1, 27.10, 210, 1.06);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Anubis', 11, 13, 5, 2616);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 13, 20, 9, 50.1, 46.58, 117, 0.49),
 (@g, 11, 4, 11, 18, 7, 41.8, 27.66, 88, 0.41),
 (@g, 12, 4, 16, 19, 8, 73.1, 58.15, 184, 0.75),
 (@g, 19, 4, 15, 18, 9, 66.3, 39.05, 152, 0.7),
 (@g, 20, 4, 13, 16, 4, 55.6, 45.63, 133, 0.62),
 (@g, 21, 5, 21, 13, 7, 90.3, 42.04, 224, 1.29),
 (@g, 22, 5, 22, 12, 8, 90.5, 38.06, 223, 1.41),
 (@g, 23, 5, 14, 16, 5, 57.3, 57.08, 136, 0.66),
 (@g, 24, 5, 19, 16, 1, 77.1, 32.07, 201, 0.97),
 (@g, 25, 5, 23, 11, 3, 96.2, 35.59, 249, 1.59);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Train', 13, 10, 4, 2369);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 10, 4, 20, 13, 7, 86.5, 36.74, 215, 1.22),
 (@g, 11, 4, 16, 15, 1, 72.1, 33.90, 188, 0.87),
 (@g, 12, 4, 15, 14, 4, 66.5, 49.09, 170, 0.83),
 (@g, 19, 4, 15, 13, 7, 68.1, 46.60, 158, 0.89),
 (@g, 20, 4, 17, 12, 5, 73.0, 59.13, 168, 1.07),
 (@g, 21, 5, 15, 15, 6, 61.9, 42.54, 135, 0.76),
 (@g, 22, 5, 14, 18, 4, 75.8, 57.95, 172, 0.73),
 (@g, 23, 5, 14, 19, 6, 72.2, 37.95, 163, 0.69),
 (@g, 24, 5, 15, 20, 9, 76.1, 35.80, 182, 0.72),
 (@g, 25, 5, 19, 14, 8, 93.6, 25.62, 230, 1.17);
-- Siam Phoenix 1 : 2 Ayutthaya Archers
SET @m = (SELECT id FROM matches WHERE stage_id = 2 AND bracket_round = 1 AND bracket_slot = 3);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Train', 13, 10, 2, 2668);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 16, 16, 8, 77.9, 48.66, 177, 0.87),
 (@g, 5, 2, 14, 14, 1, 72.9, 27.49, 162, 0.84),
 (@g, 6, 2, 18, 14, 4, 81.0, 37.33, 185, 1.05),
 (@g, 15, 2, 16, 14, 7, 70.0, 28.64, 186, 0.9),
 (@g, 16, 2, 17, 14, 4, 84.7, 43.36, 191, 1.03),
 (@g, 31, 7, 16, 15, 1, 79.5, 46.23, 198, 0.92),
 (@g, 32, 7, 13, 16, 6, 62.1, 30.67, 164, 0.66),
 (@g, 33, 7, 15, 20, 1, 63.7, 52.22, 169, 0.64),
 (@g, 34, 7, 14, 20, 5, 62.1, 57.96, 167, 0.6),
 (@g, 35, 7, 18, 13, 6, 76.9, 34.28, 170, 1.07);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Dust2', 5, 13, 7, 1890);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 11, 16, 7, 60.8, 59.93, 150, 0.58),
 (@g, 5, 2, 11, 16, 6, 74.1, 33.40, 184, 0.67),
 (@g, 6, 2, 10, 14, 6, 63.0, 59.80, 168, 0.61),
 (@g, 15, 2, 12, 16, 4, 72.9, 32.44, 179, 0.7),
 (@g, 16, 2, 10, 16, 5, 52.6, 33.40, 126, 0.49),
 (@g, 31, 7, 15, 11, 4, 92.1, 33.85, 221, 1.16),
 (@g, 32, 7, 12, 12, 5, 62.8, 55.06, 143, 0.77),
 (@g, 33, 7, 15, 11, 8, 92.2, 50.78, 232, 1.16),
 (@g, 34, 7, 16, 10, 7, 87.4, 52.21, 225, 1.26),
 (@g, 35, 7, 15, 10, 8, 81.2, 32.95, 206, 1.17);
INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds) VALUES
 (@m, 'Inferno', 10, 13, 7, 2323);
SET @g = LAST_INSERT_ID();
INSERT INTO player_game_stats (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating) VALUES
 (@g, 4, 2, 10, 22, 3, 46.0, 41.15, 109, 0.4),
 (@g, 5, 2, 14, 19, 2, 69.8, 51.30, 166, 0.67),
 (@g, 6, 2, 13, 18, 2, 66.8, 31.96, 175, 0.64),
 (@g, 15, 2, 14, 17, 5, 62.5, 29.55, 161, 0.67),
 (@g, 16, 2, 16, 16, 5, 76.0, 42.99, 172, 0.86),
 (@g, 31, 7, 20, 13, 1, 97.1, 36.73, 241, 1.29),
 (@g, 32, 7, 15, 14, 3, 66.9, 34.19, 174, 0.84),
 (@g, 33, 7, 14, 15, 9, 55.7, 50.37, 139, 0.68),
 (@g, 34, 7, 17, 14, 9, 76.2, 47.27, 190, 0.98),
 (@g, 35, 7, 19, 11, 8, 91.6, 40.99, 223, 1.36);

-- quick checks
SELECT COUNT(*) AS players FROM players;
SELECT status, COUNT(*) AS matches FROM matches GROUP BY status;
CALL event_standings(1);
