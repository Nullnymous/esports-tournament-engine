// controllers/playerController.js
const pool = require('../db');
const { toId, isDate, fail, isFkInUse, isFkMissing, isDuplicate } = require('../utils/http');

function checkPlayer(body, partial) {
  if (!partial || body.real_name !== undefined) {
    const n = String(body.real_name ?? '').trim();
    if (n.length < 1 || n.length > 100) return 'Real name must be 1-100 characters.';
  }
  if (!partial || body.handle !== undefined) {
    const h = String(body.handle ?? '').trim();
    if (!/^[a-zA-Z0-9_.-]{2,50}$/.test(h)) return 'Handle must be 2-50 letters, numbers, _ . or -';
  }
  return null;
}

// GET /players   (current team = roster row with left_at IS NULL)
exports.list = async (req, res) => {
  try {
    const [rows] = await pool.execute(
      `SELECT p.id, p.real_name, p.handle, t.id AS team_id, t.name AS team, r.role
         FROM players p
         LEFT JOIN roster_membership r ON r.player_id = p.id AND r.left_at IS NULL
         LEFT JOIN teams t ON t.id = r.team_id
        ORDER BY p.handle`);
    res.json(rows);
  } catch (err) {
    fail(res, err);
  }
};

// POST /players  { real_name, handle, team_id?, role?, joined_at? }
// Adding a player WITH a team = 2 inserts. Use a transaction so we never
// end up with half of it (a player saved but the roster row failed).
exports.create = async (req, res) => {
  const problem = checkPlayer(req.body, false);
  if (problem) return res.status(400).json({ error: problem });

  const teamId = req.body.team_id ? toId(req.body.team_id) : null;
  if (req.body.team_id && !teamId) return res.status(400).json({ error: 'Team id must be a positive whole number.' });
  const joined = req.body.joined_at || new Date().toISOString().slice(0, 10);
  if (teamId && !isDate(joined)) return res.status(400).json({ error: 'Joined date must be a real date (YYYY-MM-DD).' });
  const role = String(req.body.role ?? '').trim().slice(0, 45) || null;

  const conn = await pool.getConnection();   // ONE connection for the whole transaction
  try {
    await conn.beginTransaction();
    const [r] = await conn.execute(
      'INSERT INTO players (real_name, handle) VALUES (?, ?)',
      [String(req.body.real_name).trim(), String(req.body.handle).trim()]);
    if (teamId) {
      await conn.execute(
        'INSERT INTO roster_membership (player_id, team_id, role, joined_at) VALUES (?, ?, ?, ?)',
        [r.insertId, teamId, role, joined]);
    }
    await conn.commit();
    res.status(201).json({ ok: true, id: r.insertId });
  } catch (err) {
    await conn.rollback();
    if (isDuplicate(err)) return res.status(409).json({ error: 'That handle is already taken.' });
    if (isFkMissing(err)) return res.status(404).json({ error: 'Team not found.' });
    fail(res, err);
  } finally {
    conn.release();
  }
};

// PATCH /players/:id  any of { real_name, handle }
exports.update = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Player id must be a positive whole number.' });
  const problem = checkPlayer(req.body, true);
  if (problem) return res.status(400).json({ error: problem });

  const sets = [];
  const params = [];
  if (req.body.real_name !== undefined) { sets.push('real_name = ?'); params.push(String(req.body.real_name).trim()); }
  if (req.body.handle !== undefined)    { sets.push('handle = ?');    params.push(String(req.body.handle).trim()); }
  if (sets.length === 0) return res.status(400).json({ error: 'Nothing to update.' });

  try {
    params.push(id);
    const [r] = await pool.execute(`UPDATE players SET ${sets.join(', ')} WHERE id = ?`, params);
    if (r.affectedRows === 0) return res.status(404).json({ error: 'Player not found.' });
    res.json({ ok: true, id });
  } catch (err) {
    if (isDuplicate(err)) return res.status(409).json({ error: 'That handle is already taken.' });
    fail(res, err);
  }
};

// DELETE /players/:id
// Remove the roster history and the player together (transaction).
// If the player has match stats the FK stops us -> rollback -> 409.
exports.remove = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Player id must be a positive whole number.' });

  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    await conn.execute('DELETE FROM roster_membership WHERE player_id = ?', [id]);
    const [r] = await conn.execute('DELETE FROM players WHERE id = ?', [id]);
    if (r.affectedRows === 0) {
      await conn.rollback();
      return res.status(404).json({ error: 'Player not found.' });
    }
    await conn.commit();
    res.json({ ok: true, id });
  } catch (err) {
    await conn.rollback();
    if (isFkInUse(err)) return res.status(409).json({ error: 'This player has match stats and cannot be deleted.' });
    fail(res, err);
  } finally {
    conn.release();
  }
};
