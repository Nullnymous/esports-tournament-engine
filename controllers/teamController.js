// controllers/teamController.js
const pool = require('../db');
const { toId, fail, isFkInUse, isDuplicate } = require('../utils/http');

// name is required; logo_url is optional: a file in /logos/ or an https:// link
function checkTeam(body, partial) {
  if (!partial || body.name !== undefined) {
    const name = String(body.name ?? '').trim();
    if (name.length < 1 || name.length > 100) return 'Team name must be 1-100 characters.';
  }
  if (body.logo_url) {
    const url = String(body.logo_url).trim();
    if (url.length > 255) return 'Logo link must be at most 255 characters.';
    if (!/^(\/logos\/[\w.-]+\.(svg|png|jpe?g|webp)|https:\/\/\S+)$/i.test(url)) {
      return 'Logo must be a file in /logos/ (e.g. /logos/tigers.svg) or an https:// link.';
    }
  }
  return null;
}
const logoOf = (body) => (body.logo_url ? String(body.logo_url).trim() : null);

// GET /teams
exports.list = async (req, res) => {
  try {
    const [rows] = await pool.execute(
      `SELECT t.id, t.name, t.logo_url,
              (SELECT COUNT(*) FROM roster_membership r
                WHERE r.team_id = t.id AND r.left_at IS NULL) AS players
         FROM teams t
        ORDER BY t.name`);
    res.json(rows);
  } catch (err) {
    fail(res, err);
  }
};

// GET /teams/:id  -> team + current roster, former players, its matches and its events
exports.getOne = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Team id must be a positive whole number.' });
  try {
    const [teams] = await pool.execute('SELECT id, name, logo_url FROM teams WHERE id = ?', [id]);
    if (teams.length === 0) return res.status(404).json({ error: 'Team not found.' });
    // current players: roster rows that are still open (left_at IS NULL)
    const [roster] = await pool.execute(
      `SELECT p.id, p.handle, p.real_name, r.role, r.joined_at
         FROM roster_membership r JOIN players p ON p.id = r.player_id
        WHERE r.team_id = ? AND r.left_at IS NULL
        ORDER BY r.joined_at`, [id]);
    // former players: roster rows that were closed
    const [former] = await pool.execute(
      `SELECT p.id, p.handle, p.real_name, r.role, r.joined_at, r.left_at
         FROM roster_membership r JOIN players p ON p.id = r.player_id
        WHERE r.team_id = ? AND r.left_at IS NOT NULL
        ORDER BY r.left_at DESC`, [id]);
    // every match the team is in, oldest first (the page splits results / upcoming)
    const [matches] = await pool.execute(
      `SELECT m.id, m.status, m.format, m.scheduled_at, m.team1_score, m.team2_score,
              t1.name AS team1, t2.name AS team2, w.name AS winner,
              s.name AS stage, e.id AS event_id, e.name AS event
         FROM matches m
         JOIN event_stages s ON s.id = m.stage_id
         JOIN events e       ON e.id = s.event_id
         LEFT JOIN teams t1  ON t1.id = m.team1_id
         LEFT JOIN teams t2  ON t2.id = m.team2_id
         LEFT JOIN teams w   ON w.id = m.winner_team_id
        WHERE m.team1_id = ? OR m.team2_id = ?
        ORDER BY m.scheduled_at IS NULL, m.scheduled_at, m.id`, [id, id]);
    const [events] = await pool.execute(
      `SELECT e.id, e.name, e.start_date, e.end_date, et.seed
         FROM event_teams et JOIN events e ON e.id = et.event_id
        WHERE et.team_id = ?
        ORDER BY e.start_date DESC`, [id]);
    res.json({ ...teams[0], roster, former, matches, events });
  } catch (err) {
    fail(res, err);
  }
};

// POST /teams  { name, logo_url? }
exports.create = async (req, res) => {
  const problem = checkTeam(req.body, false);
  if (problem) return res.status(400).json({ error: problem });
  try {
    const [r] = await pool.execute('INSERT INTO teams (name, logo_url) VALUES (?, ?)',
      [String(req.body.name).trim(), logoOf(req.body)]);
    res.status(201).json({ ok: true, id: r.insertId });
  } catch (err) {
    if (isDuplicate(err)) return res.status(409).json({ error: 'A team with this name already exists.' });
    fail(res, err);
  }
};

// PATCH /teams/:id  any of { name, logo_url }   (logo_url "" or null = remove the logo)
exports.update = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Team id must be a positive whole number.' });
  const problem = checkTeam(req.body, true);
  if (problem) return res.status(400).json({ error: problem });

  const sets = [];
  const params = [];
  if (req.body.name !== undefined)     { sets.push('name = ?');     params.push(String(req.body.name).trim()); }
  if (req.body.logo_url !== undefined) { sets.push('logo_url = ?'); params.push(logoOf(req.body)); }
  if (sets.length === 0) return res.status(400).json({ error: 'Nothing to update.' });
  try {
    params.push(id);
    const [r] = await pool.execute(`UPDATE teams SET ${sets.join(', ')} WHERE id = ?`, params);
    if (r.affectedRows === 0) return res.status(404).json({ error: 'Team not found.' });
    res.json({ ok: true, id });
  } catch (err) {
    if (isDuplicate(err)) return res.status(409).json({ error: 'A team with this name already exists.' });
    fail(res, err);
  }
};

// DELETE /teams/:id  -> 409 if the team is used by matches / events / rosters
exports.remove = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Team id must be a positive whole number.' });
  try {
    const [r] = await pool.execute('DELETE FROM teams WHERE id = ?', [id]);
    if (r.affectedRows === 0) return res.status(404).json({ error: 'Team not found.' });
    res.json({ ok: true, id });
  } catch (err) {
    if (isFkInUse(err)) {
      return res.status(409).json({ error: 'This team is still used by matches, events or a roster.' });
    }
    fail(res, err);
  }
};
