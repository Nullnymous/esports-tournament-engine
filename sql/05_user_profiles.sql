-- Run once on databases created before user profile settings were added.
USE matchpoint;
ALTER TABLE users
  ADD COLUMN display_name VARCHAR(60) NOT NULL DEFAULT '' AFTER username,
  ADD COLUMN profile_picture_url VARCHAR(2048) NULL AFTER display_name;
