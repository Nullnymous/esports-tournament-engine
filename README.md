# MatchPoint - esports tournament tracker (CSS326 final project)

## 1. Set up the database (MySQL Workbench, root)
Run in this order:
1. `sql/01_schema.sql` - fresh `matchpoint` database with its tables (no data)
2. `sql/02_routines.sql` - the winner triggers, `event_standings` + `advance_winner` procedures
3. `sql/03_accounts.sql` - `matchpoint_app` MySQL account (least privilege)
4. `sql/04_sample_data.sql` - sample data (SIIT Esports Cup = playoffs bracket, Rangsit Winter Clash = group stage table; 8 teams, 24 players, 12 matches) + demo logins

Running 01 again resets everything, so run 02, 03 and 04 again after it.
**Shortcut:** `sql/reset_demo.sql` is 01-04 in one file - run it to reset the demo data in one click.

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

## 6. Demo test cases (same order as the Demo Guide, 10 min hard stop)

**Before we are called:** run `sql/reset_demo.sql` in Workbench, `npm start`, open 3 browser windows (normal + private + another browser) logged in as admin / dev / fan, open `sql/demo_queries.sql` in a Workbench query tab, open in the editor: `.env`, `db.js`, `routes/teams.js`, `controllers/teamController.js`, `middleware/auth.js`, `utils/http.js` (`fail()`), `sql/02_routines.sql`. Make the font bigger. Timekeeper signals at 5:00 and 8:30.

If something breaks: say so, go to the next test case. If the data is messy, run `sql/reset_demo.sql` again and log in again.

| ID | Time | Criterion | Role | Steps | Expected | Pass |
|---|---|---|---|---|---|---|
| — | 0:00 | Intro (Professionalism) | — | Members + who did what, problem in one sentence, 3 roles, Node.js + Express + MySQL | | |
| TC01 | 0:45 | ERD & schema | — | ERD in Workbench (Database > Reverse Engineer). Name the relationships: teams 1:N roster_membership N:1 players, events 1:N event_stages 1:N matches, events M:N teams via event_teams. Open `matches` in schema view | 12 tables · `matches.team1_id` FK -> `teams.id`, `matches.stage_id` FK -> `event_stages.id` | ☐ |
| TC02 | 1:45 | ERD & schema | — | `.env` -> `db.js` (pool reads `process.env`) -> `controllers/eventController.js` `standings` / `bracket` (joins matches, stages, teams) | app reaches MySQL only through the pool | ☐ |
| TC03 | 2:15 | CRUD Create | admin | Manage > Teams > add "Thammasat Titans" > Save. Re-run `SELECT * FROM teams` | new team in the list and in MySQL | ☐ |
| TC04 | 2:50 | CRUD Read + navigation | fan | Tournaments -> Teams -> click a team (detail) -> Players | list + detail pages load, nav bar works | ☐ |
| TC05 | 3:20 | CRUD Update | admin | Edit "Thammasat Titans" -> "TU Titans". Re-run SELECT | new name in UI and MySQL | ☐ |
| TC06 | 3:50 | CRUD Delete | admin | Delete "TU Titans". Then try deleting "Bangkok Tigers" | first is gone from UI + MySQL · second 409 "still used by matches" (FK protects data) | ☐ |
| TC07 | 4:30 | CRUD validation | admin | Add a team with an empty name | red error message, no row added | ☐ |
| TC08 | 5:00 | Access control | fan | No Manage link. Browser console (snippet A below) sends `POST /teams` with the fan's session | button hidden · server returns 403 `You are not allowed to do that.` Show `requireRole` in `middleware/auth.js` | ☐ |
| TC09 | 5:45 | Access control | dev / admin | dev: Manage > Users, change fan -> admin and back. Try to edit a tournament with snippet B (403), send a change request instead. admin: no Users tab, sees the request under Change requests and answers it. Optional: admin tries to save a Rangsit Winter Clash match -> 403 "Only this tournament organizer..." (it belongs to admin2) | only dev manages users · only the organizer admin changes a tournament | ☐ |
| TC10 | 6:45 | Security | — | Type `' OR '1'='1` as username and password | "Username or password is incorrect.", no SQL error | ☐ |
| TC11 | 7:15 | Security | — | `?` placeholders in `teamController.js`, `.env` in `.gitignore`, `03_accounts.sql` grants (no DROP/ALTER) | no credentials or string-built SQL in code | ☐ |
| TC12 | 7:45 | Security | admin | Add a team called "Bangkok Tigers" (duplicate). Show `fail()` in `utils/http.js`. Optional: `SELECT username, password_hash FROM users` | short message, no MySQL error text · detail only in the server log · passwords are scrypt hashes | ☐ |
| TC13 | 8:15 | Trigger | admin | Manage > Matches: Chao Phraya Wolves vs Pathum Panthers (SIIT Cup, round 1 slot 4). First 1 : 1 finished > Save, then 1 : 2 finished > Save. Re-run the bracket SELECT | draw refused by SIGNAL · Winner column fills in by itself (`trg_matches_winner_update`), match 10 `winner_team_id` = 6 | ☐ |
| TC14 | 8:50 | Stored procedure | admin | Same save as TC13. Tournaments > SIIT Esports Cup > Overview, then the bracket SELECT again and `CALL event_standings(1);` | Panthers appear in the semi-final by themselves (match 12 `team2_id` = 6, `advance_winner` in the same transaction as the save) · standings come from the procedure | ☐ |
| — | 9:30 | Wrap-up | — | "We ran 14 test cases covering all 7 criteria; all passed." | | |

**Browser console snippets** (Chrome: Cmd + Option + J, type `allow pasting` once per window, then paste):

```js
// A - fan window: create a team without being admin -> 403
await (await fetch('/teams', {method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify({name:'Hack Team'})})).json()

// B - dev window: change a tournament without being its organizer -> 403
await (await fetch('/events/1', {method:'PATCH', headers:{'Content-Type':'application/json'}, body:JSON.stringify({name:'x'})})).json()
```

Extra cases if Q&A asks (not in the 10 minutes): Result form on "Siam Phoenix vs Rangsit Rockets" (maps + player stats in one transaction) · Move player beam to Rangsit Rockets (transaction) · try to finish Ayutthaya Archers vs TBD ("Both teams must be known").

**Q&A:** the evaluators ask individual members. Each person should also be able to explain one feature they did not build: button click -> route -> middleware -> controller -> SQL.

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
