-- =====================================================================
-- MatchPoint - 03_accounts.sql  (run THIRD, as root)
-- Least privilege: the web app logs in with its own MySQL account.
-- It can read/change ROWS and run our procedure, nothing else
-- (no CREATE / DROP / ALTER), so even a bug cannot destroy the schema.
-- =====================================================================
USE matchpoint;

DROP USER IF EXISTS 'matchpoint_app'@'localhost';
CREATE USER 'matchpoint_app'@'localhost' IDENTIFIED BY 'MatchPoint_App_2026!';

GRANT SELECT, INSERT, UPDATE, DELETE ON matchpoint.* TO 'matchpoint_app'@'localhost';
GRANT EXECUTE ON matchpoint.* TO 'matchpoint_app'@'localhost';

SHOW GRANTS FOR 'matchpoint_app'@'localhost';

-- Demo logins for the web app (rows in the users table, password = scrypt hash)
--   dev   / dev12345    developer
--   admin / admin1234   admin
--   fan   / fan12345    user
DELETE FROM users;
INSERT INTO users (username, password_hash, role) VALUES
 ('dev',   'scrypt$34ec357a3797efca96ab9c67706c5f60$3a73de6c0c421bc237703da164ea19a4ffda53365a03dd15c43c85cd037ede8657747e13d6a28f0da2ef3cb6d577efaa40fb0ce5a90d53e36e1d60ab34ed3db3', 'developer'),
 ('admin', 'scrypt$0ee1b02e7dea8cf4141e1d9882c772eb$00b893f864b2b2c8fb733501de8c516c50f446fd56ac23ab2c2429ba5c2c7852962506f9a5776a47de11fffb8500617f94d4b06dee5811f70f9b2ce08cf6f25c', 'admin'),
 ('fan',   'scrypt$ba73ecea8b65bc6d10ca6ce40008ca44$2a85502e9a3929bfa1d6fc4027fec7cdf1b15d28561523cc6bab4d41266aea3abbd54e26b5625433b981c175d4fc87f1d246bd5f5c8455927039c2c1235f045b', 'user');
