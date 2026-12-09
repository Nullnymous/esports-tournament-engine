# MatchPoint - esports tournament engine

![ER Diagram](docs/er_diagram_final.png)

*(Note: You can also see ER Diagram in [`docs/er_diagram_final.mmd`](docs/er_diagram_final.mmd))*

## 1. Set up the database (MySQL Workbench, root)
Run in this order:
1. [`sql/01_schema.sql`](sql/01_schema.sql) - fresh `matchpoint` database with its tables (no data)
2. [`sql/02_routines.sql`](sql/02_routines.sql) - the winner triggers, `event_standings` + `advance_winner` procedures
3. [`sql/03_accounts.sql`](sql/03_accounts.sql) - `matchpoint_app` MySQL account (least privilege)
4. [`sql/04_sample_data.sql`](sql/04_sample_data.sql) - sample data (SIIT Esports Cup = playoffs bracket, Rangsit Winter Clash = group stage table; 8 teams, 24 players, 12 matches) + demo logins

Running 01 again resets everything, so run 02, 03 and 04 again after it.
**Shortcut:** [`sql/reset_demo.sql`](sql/reset_demo.sql) is 01-04 in one file - run it to reset the demo data in one click.

## 2. Run the app
```bash
cp .env.example .env   # then set DB_PASS to the password in sql/03_accounts.sql (MatchPoint_App_2026!)
npm install
npm run dev            # http://localhost:3000  (change PORT in .env if 3000 is busy)
```

| Username | Password | Role | Can do |
|---|---|---|---|
| dev | dev12345 | developer | view tournament details, manage users / roles, submit tournament change requests |
| admin | admin1234 | admin | manage tournaments they organize (SIIT Esports Cup 2026), teams, players, matches |
| admin2 | admin1234 | admin | organizer of Rangsit Winter Clash - shows that one admin cannot change another admin's tournament |
| fan | fan12345 | user | read only |

## 3. Pages
- [`index.html`](public/index.html) - Tournaments: pick an event, then 3 tabs (kept in the URL, e.g. `?event=1&tab=matches`)
  - Overview: scoreboard of the latest match, latest results, up next, standings + wins chart, top players, participating teams (like vlr.gg: name, big logo, seed; hover a card (tap on a phone), or **Show rosters** for all, to see the players each team had on the event's start date, from `roster_membership.joined_at` / `left_at`)
  - Match details: read and post comments below the maps and player stats for each completed match (posting requires login)
  - Matches: every match (filter by stage / status, grouped by day), click a match for maps + player stats
  - Bracket: see below
- [`teams.html`](public/teams.html) - all teams with search; `teams.html?id=N` = team page (current players, former players from `roster_membership.left_at`, latest results, up next, events it played). Team names on the other pages link here
- [`players.html`](public/players.html) - all players with search; `players.html?id=N` = profile (rating, ACS, ADR, K/D, team history, recent maps) + compare with another player
- [`settings.html`](public/settings.html) - signed-in users can edit their display name and profile picture URL
- Overview stage tabs show the current/latest group standings or knockout bracket for the chosen event. Knockout brackets (4/8/16 teams), both halves meet at the final, winners' path in yellow. Drawn by `public/bracket.js`.
- [`admin.html`](public/admin.html) - admins manage their own tournaments and respond to developer change requests; developers can view tournament details read-only, submit requests, assign organizers to legacy unassigned tournaments, and manage users. Players: move a player to another team. Matches: **Result** opens a form to enter every map and player stats.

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

Events without an organizer can be assigned by a developer from Manage → Change requests.

## 5. Project structure
```
server.js            json, session, static files, routers, error handler
db.js                one mysql2 pool, login from .env
middleware/auth.js   requireLogin, requireRole(...roles), canManage, devOnly
utils/passwords.js   scrypt hash + verify
utils/http.js        toId(), isDate(), fail() generic 500, FK / CHECK / SIGNAL helpers
routes/*.js          URL -> middleware -> controller
controllers/*.js     SQL, always with ? placeholders
public/              index.html (Overview / Matches / Player Stats tabs; Overview draws the bracket for playoff stages), bracket.js, settings.html, teams.html, players.html, admin.html, common.js, style.css
public/logos/        team logos (game-icons.net, CC BY 3.0 - see CREDITS.txt)
sql/                 01 tables · 02 triggers + procedures · 03 MySQL account · 04 sample data · reset_demo.sql (01-04 in one file) · demo_queries.sql (Workbench SELECTs)
```

## 6. How the bracket works
- `matches.bracket_round` / `bracket_slot` say where a match sits (round 1 = first round, slots top to bottom). Group matches leave them empty.
- Winner of (round r, slot s) goes to (round r+1, slot ceil(s/2)): odd slot -> team1, even slot -> team2. Teams not known yet are NULL ("TBD").
- `advance_winner(match_id)` does the move. It is a procedure, not a trigger, because MySQL does not let a trigger on `matches` change other rows of `matches` (error 1442). The app calls it right after saving a finished result, inside one transaction.
- To start a new bracket: add the round 1 matches with round = 1 and slot = 1..n (Manage > Matches). The rest of the bracket fills in as results come in.

## 7. Team logos
- `teams.logo_url` holds the logo path, e.g. `/logos/tigers.svg`. Empty = the page shows the team initials instead.
- Admin can set or change it in Manage > Teams (a file in `/logos/` or an `https://` link; anything else is rejected).
- The 8 sample logos are icons from game-icons.net by Lorc and Delapouite, licensed CC BY 3.0. The credit line at the bottom of the pages is required by that licence - keep it.

## Contributors
Everyone must be able to explain their part. Suggested split, following the proposal roles:

| Member | Dir | Role |
|---|---|---|
| Yanawut (DB design + prototype features) | `sql/01-04`, ERD, `public/players.html`, result form in `public/admin.html`, `saveResult` / `transfer` / `compare` / `leaderboard` | tables + PK/FK, CHECK constraints, the two triggers, `event_standings`, `advance_winner`, least-privilege account; player profile + compare, top players, entering maps and stats in one transaction, player transfer (these features come from the prototype Yanawut built) |
| Nuttapong (backend) | `routes/`, `controllers/`, `utils/http.js` | a request from route to SQL, `?` placeholders, validation, FK errors -> 409, transactions in player create/delete and match save |
| Hebi (frontend) | `public/` | `api()` helper, how pages call the API, filters, bracket drawing, login dialog |
| John (PM) | `server.js`, `db.js`, `middleware/auth.js`, `utils/passwords.js` | sessions, 3 roles, password hashing, `.env`, the overall flow; runs the demo script above |
