# MatchPoint - esports tournament tracker (CSS326 final project)

## 1. Set up the database (MySQL Workbench, root)
Run in this order:
1. `sql/01_schema.sql` - fresh `matchpoint` database with its tables (no data)
2. `sql/02_routines.sql` - the winner triggers, `event_standings` + `advance_winner` procedures
3. `sql/03_accounts.sql` - `matchpoint_app` MySQL account (least privilege)
4. `sql/04_sample_data.sql` - sample data (2 events, 8 teams, 24 players, 10 matches) + demo logins
5. `sql/05_user_profiles.sql` - only for a database made before profile settings existed: adds `users.display_name` and `users.profile_picture_url`. Skip it after a fresh 01 (01 already has both columns)
6. `sql/06_match_comments.sql` - adds comments to completed match history for existing databases (fresh 01 already includes the table)
7. `sql/07_tournament_change_requests.sql` - only for an existing database: adds `events.organizer_id` + the change request table and gives old events to `admin` (fresh 01 + 04 already do this)

Running 01 again resets everything, so run 02, 03 and 04 again after it.

## 2. Run the app
```bash
cp .env.example .env   # then set DB_PASS to the password in sql/03_accounts.sql (MatchPoint_App_2026!)
npm install
npm run dev            # http://localhost:3000  (change PORT in .env if 3000 is busy)
```

| Username | Password | Role | Can do |
|---|---|---|---|
| dev | dev12345 | developer | view tournament details, manage users / roles, submit tournament change requests |
| admin | admin1234 | admin | manage tournaments they organize, teams, players, matches |
| fan | fan12345 | user | read only |

## 3. Pages
- `index.html` - Tournaments: pick an event, then 3 tabs (kept in the URL, e.g. `?event=1&tab=matches`)
  - Overview: scoreboard of the latest match, latest results, up next, standings + wins chart, top players, participating teams (like vlr.gg: name, big logo, seed; hover a card (tap on a phone), or **Show rosters** for all, to see the players each team had on the event's start date, from `roster_membership.joined_at` / `left_at`)
  - Match details: read and post comments below the maps and player stats for each completed match (posting requires login)
  - Matches: every match (filter by stage / status, grouped by day), click a match for maps + player stats
  - Bracket: see below
- `teams.html` - all teams with search; `teams.html?id=N` = team page (current players, former players from `roster_membership.left_at`, latest results, up next, events it played). Team names on the other pages link here
- `players.html` - all players with search; `players.html?id=N` = profile (rating, ACS, ADR, K/D, team history, recent maps) + compare with another player
- `settings.html` - signed-in users can edit their display name and profile picture URL
- Overview stage tabs show the current/latest group standings or knockout bracket for the chosen event. Knockout brackets (4/8/16 teams), both halves meet at the final, winners' path in yellow. Drawn by `public/bracket.js`.
- `admin.html` - admins manage their own tournaments and respond to developer change requests; developers can view tournament details read-only, submit requests, assign organizers to legacy unassigned tournaments, and manage users. Players: move a player to another team. Matches: **Result** opens a form to enter every map and player stats.

## 4. Routes
| Method | Route | Who |
|---|---|---|
| POST | /auth/register, /auth/login, /auth/logout · GET /auth/me · PATCH /auth/profile | profile update requires login |
| GET | /events, /events/:id, /events/:id/teams, /events/:id/standings, /events/:id/bracket, /events/:id/leaderboard, /events/:id/player-stats | anyone |
| GET | /events/manage | admin and developer |
| GET | /matches/:id/comments · POST /matches/:id/comments | read public; posting requires login |
| POST / PATCH / DELETE | /events, /events/:id, /events/:id/stages (+ /:stageId), /events/:id/teams | organizer admin |
| POST /events/:id/requests, GET /requests | developer submits and views own requests; organizer admin views incoming requests |
| PATCH /requests/:id | owning admin responds to a pending request |
| PATCH /events/:id/organizer, GET /events/organizers | developer; assign an organizer only to an unassigned event |
| GET | /teams, /teams/:id (+ former players, matches, events), /players, /players/:id, /players/compare?a=&b=, /matches?event_id=, /matches/:id | anyone |
| POST / PATCH / DELETE | /teams, /players | admin |
| POST / PATCH / DELETE | /matches (+ /:id), /matches/:id/result (maps + stats) | owning admin |
| GET / PATCH / DELETE | /users, /users/:id/role, /users/:id | developer |

Existing databases must run `sql/07_tournament_change_requests.sql` once using a MySQL account with schema-change privileges. Events without an organizer can then be assigned by a developer from Manage → Change requests.

## 5. Project structure
```
server.js            json, session, static files, routers, error handler
db.js                one mysql2 pool, login from .env
middleware/auth.js   requireLogin, requireRole(...roles), canManage, devOnly
utils/passwords.js   scrypt hash + verify
utils/http.js        toId(), isDate(), fail() generic 500, FK / CHECK / SIGNAL helpers
routes/*.js          URL -> middleware -> controller
controllers/*.js     SQL, always with ? placeholders
public/              index.html (Overview / Matches / Bracket tabs), bracket.js, teams.html, players.html, admin.html, common.js, style.css
public/logos/        team logos (game-icons.net, CC BY 3.0 - see CREDITS.txt)
sql/                 01 tables · 02 triggers + procedures · 03 MySQL account · 04 sample data
```

## 6. Demo test cases (follow the rubric order)

| # | Criterion | Test case | Expected |
|---|---|---|---|
| 1 | ER & Schema (6) | Show ERD, then the tables in Workbench. Point at PK/FK, e.g. `matches.team1_id -> teams.id`. Show `.env` -> `db.js` -> a controller | 10 tables match the ERD |
| 2 | CRUD (7) | Log in as admin. Teams tab: add "Thammasat Titans" -> edit name -> delete | each change shows in Workbench `SELECT * FROM teams` |
| 2 | CRUD validation | Add a team with an empty name / add an event with end date before start | red error message, nothing saved |
| 2 | CRUD + FK | Delete "Bangkok Tigers" | 409 "still used by matches..." (FK protects data) |
| 3 | UI (3) | Move between Tournaments, Players and Manage. Switch events with the event picker, then the Overview / Matches / Bracket tabs (the event stays the same). Use the Stage / Status filters | smooth, 3 pages |
| 4 | Roles (4) | Log in (button top right) as **fan**: no Manage link, Manage page says read only. In Postman send `POST /auth/login` as fan first, then `POST /teams` | 403 (without the login it is 401) |
| 4 | Roles | Log in as **admin**: no Users tab. **dev**: Users tab, change fan -> admin | only developer sees users |
| 5 | Security (4) | Show `?` placeholders in a controller, credentials in `.env`, `03_accounts.sql` grants. Type `' OR 1=1 --` as a username | login fails normally, no SQL error shown |
| 6 | Trigger (3) | Matches tab: match 3 -> score 2 : 0, status finished -> Save | Winner column fills in by itself (trigger) |
| 6 | Trigger guard | Set 1 : 1 and finished | "A finished match cannot be a draw." (SIGNAL) |
| 6 | Procedure | Tournaments page standings, or `CALL event_standings(1);` in Workbench | wins / losses update after test above |
| 6 | Bracket guard | Do this BEFORE the bracket step: try to finish the semi-final Ayutthaya Archers vs TBD | "Both teams must be known before a match can finish." |
| 6 | Bracket procedure | Bracket tab: Wolves vs Panthers is still to play. Manage > Matches: set it 1 : 2, finished, Save. Reload the Bracket tab | Panthers appear in the semi-final by themselves (`advance_winner` called in the same transaction as the save) |
| 6 | Result form (transaction + trigger + procedure) | Manage > Matches > **Result** on "Siam Phoenix vs Rangsit Rockets": Mirage 13-8, Nuke 13-11, a few player stats, Save | match becomes 2 : 0 finished, winner set by the trigger, stats show in the match detail, the player profile and Top players |
| 6 | Transfer (transaction) | Manage > Players > Move player: beam to Rangsit Rockets | old roster row closed, new one opened; profile team history shows both |
| 6 | Transaction (bonus) | Add a player with a team (2 inserts in one transaction). Delete player `krit` who has stats | added OK / 409 and roster row is NOT lost (rollback) |
| 7 | Q&A (3) | Each member explains the files they own | |

## 7. How the bracket works
- `matches.bracket_round` / `bracket_slot` say where a match sits (round 1 = first round, slots top to bottom). Group matches leave them empty.
- Winner of (round r, slot s) goes to (round r+1, slot ceil(s/2)): odd slot -> team1, even slot -> team2. Teams not known yet are NULL ("TBD").
- `advance_winner(match_id)` does the move. It is a procedure, not a trigger, because MySQL does not let a trigger on `matches` change other rows of `matches` (error 1442). The app calls it right after saving a finished result, inside one transaction.
- To start a new bracket: add the round 1 matches with round = 1 and slot = 1..n (Manage > Matches). The rest of the bracket fills in as results come in.

## 8. Team logos
- `teams.logo_url` holds the logo path, e.g. `/logos/tigers.svg`. Empty = the page shows the team initials instead.
- Admin can set or change it in Manage > Teams (a file in `/logos/` or an `https://` link; anything else is rejected).
- The 8 sample logos are icons from game-icons.net by Lorc and Delapouite, licensed CC BY 3.0. The credit line at the bottom of the pages is required by that licence - keep it.

## 9. Who explains what in the demo (criterion 7)
Everyone must be able to explain their part. Suggested split, following the proposal roles:

| Member | Owns | Be ready to explain |
|---|---|---|
| Yanawut (DB design + prototype features) | `sql/01-04`, ERD, `public/players.html`, result form in `public/admin.html`, `saveResult` / `transfer` / `compare` / `leaderboard` | tables + PK/FK, CHECK constraints, the two triggers, `event_standings`, `advance_winner`, least-privilege account; player profile + compare, top players, entering maps and stats in one transaction, player transfer (these features come from the prototype Yanawut built) |
| Nuttapong (backend) | `routes/`, `controllers/`, `utils/http.js` | a request from route to SQL, `?` placeholders, validation, FK errors -> 409, transactions in player create/delete and match save |
| Hebi (frontend) | `public/` | `api()` helper, how pages call the API, filters, bracket drawing, login dialog |
| John (PM) | `server.js`, `db.js`, `middleware/auth.js`, `utils/passwords.js` | sessions, 3 roles, password hashing, `.env`, the overall flow; runs the demo script above |

## 10. Notes
- ERD: `docs/er_diagram_final.png` is up to date (users with roles, bracket columns, logo_url). Source: `docs/er_diagram_final.mmd` (render with Mermaid 11; `docs/mermaid-config.json` has the colours).
