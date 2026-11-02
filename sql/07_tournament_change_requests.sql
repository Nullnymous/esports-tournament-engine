-- Run once on a database made before tournament organizers existed.
-- (a fresh 01 already has these; run this as root, not matchpoint_app)
USE matchpoint;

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

-- give the old events to the demo admin
UPDATE events SET organizer_id = (SELECT id FROM users WHERE username = 'admin')
WHERE organizer_id IS NULL;
