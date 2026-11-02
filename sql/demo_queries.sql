-- MatchPoint - demo_queries.sql : keep this open in a Workbench query tab.
-- Put the cursor on a line and press Ctrl/Cmd + Enter to re-run just that query.
USE matchpoint;

-- TC03-TC06 CRUD: did the team really change in MySQL?
SELECT * FROM teams ORDER BY id DESC;

-- TC08 / TC09 browser console (NOT SQL - copy the line without the "-- ")
-- Chrome: Cmd + Option + J, type  allow pasting  once, then paste
-- A - fan window, create a team -> 403:
-- await (await fetch('/teams', {method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify({name:'Hack Team'})})).json()
-- B - dev window, change a tournament -> 403:
-- await (await fetch('/events/1', {method:'PATCH', headers:{'Content-Type':'application/json'}, body:JSON.stringify({name:'x'})})).json()

-- TC09 roles: role changes made by the developer
SELECT id, username, role FROM users;

-- TC09 change requests sent by the developer / answered by the admin
SELECT id, event_id, requester_id, message, status, response FROM tournament_change_requests;

-- TC12 passwords are stored hashed (scrypt), never as plain text
SELECT username, password_hash FROM users;

-- TC13 trigger: winner_team_id is filled in by the trigger, not by Node
SELECT id, team1_id, team2_id, team1_score, team2_score, status, winner_team_id FROM matches WHERE stage_id = 1;

-- TC14 procedure: bracket after advance_winner
SELECT id, bracket_round, bracket_slot, team1_id, team2_id, team1_score, team2_score, status, winner_team_id
  FROM matches WHERE stage_id = 2 ORDER BY bracket_round, bracket_slot;

-- TC14 procedure: Rangsit Winter Clash standings
CALL event_standings(2);

-- show the trigger and procedures exist
SHOW TRIGGERS;
SHOW PROCEDURE STATUS WHERE Db = 'matchpoint';
