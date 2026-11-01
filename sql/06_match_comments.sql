-- Run once on an existing database to add match discussion comments.
USE matchpoint;
CREATE TABLE match_comments (
  id         INT           NOT NULL AUTO_INCREMENT,
  match_id   INT           NOT NULL,
  user_id    INT           NOT NULL,
  body       VARCHAR(1000) NOT NULL,
  created_at TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_match_comments_match (match_id, created_at),
  CONSTRAINT fk_match_comment_match FOREIGN KEY (match_id) REFERENCES matches (id) ON DELETE CASCADE,
  CONSTRAINT fk_match_comment_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE = InnoDB;
