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
