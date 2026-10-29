// controllers/eventController.js - events, their stages and their teams
const pool = require('../db');
const { toId, isDate, fail, isFkInUse, isFkMissing, isDuplicate, isCheckFailed } = require('../utils/http');

// returns an error message, or null if the body is OK
// partial = true for PATCH (only check fields that are sent)
function checkEvent(body, partial) {
  if (!partial || body.name !== undefined) {
    const name = String(body.name ?? '').trim();
    if (name.length < 1 || name.length > 150) return 'Event name must be 1-150 characters.';
  }
  if (!partial || body.start_date !== undefined) {
    if (!isDate(body.start_date)) return 'Start date must be a real date (YYYY-MM-DD).';
  }
  if (body.end_date !== undefined && body.end_date !== null && body.end_date !== '') {
    if (!isDate(body.end_date)) return 'End date must be a real date (YYYY-MM-DD).';
    if (body.start_date && body.end_date < body.start_date) return 'End date cannot be before the start date.';
  }
  return null;
}

// GET /events
exports.list = async (req, res) => {
  try {
    const [rows] = await pool.execute(
      `SELECT e.id, e.name, e.start_date, e.end_date,
              (SELECT COUNT(*) FROM event_teams et WHERE et.event_id = e.id) AS team_count
         FROM events e
        ORDER BY e.start_date DESC, e.id`);
    res.json(rows);
  } catch (err) {
    fail(res, err);
  }
};

// GET /events/:id
exports.getOne = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Event id must be a positive whole number.' });
  try {
    const [events] = await pool.execute('SELECT id, name, start_date, end_date FROM events WHERE id = ?', [id]);
    if (events.length === 0) return res.status(404).json({ error: 'Event not found.' });

    const [stages] = await pool.execute(
      'SELECT id, name, format FROM event_stages WHERE event_id = ? ORDER BY id', [id]);
    const [teams] = await pool.execute(
      `SELECT t.id, t.name, et.seed, et.status
         FROM event_teams et JOIN teams t ON t.id = et.team_id
        WHERE et.event_id = ?
        ORDER BY t.name`, [id]);

    res.json({ ...events[0], stages, teams });
  } catch (err) {
    fail(res, err);
  }
};

// GET /events/:id/teams  -> teams of the event, their W-L in it, and their players
// The roster is the one on the event's start date (roster_membership joined_at / left_at),
// so an old event shows the players a team had back then.
exports.teams = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Event id must be a positive whole number.' });
  try {
    const [events] = await pool.execute('SELECT id FROM events WHERE id = ?', [id]);
    if (events.length === 0) return res.status(404).json({ error: 'Event not found.' });

    const [teams] = await pool.execute(
      `SELECT t.id, t.name, et.seed, et.status,
              COUNT(CASE WHEN m.status = 'finished' AND m.winner_team_id = t.id THEN 1 END) AS wins,
              COUNT(CASE WHEN m.status = 'finished' AND m.winner_team_id <> t.id THEN 1 END) AS losses
         FROM event_teams et
         JOIN teams t ON t.id = et.team_id
         LEFT JOIN event_stages s ON s.event_id = et.event_id
         LEFT JOIN matches m ON m.stage_id = s.id AND (m.team1_id = t.id OR m.team2_id = t.id)
        WHERE et.event_id = ?
        GROUP BY t.id, t.name, et.seed, et.status
        ORDER BY et.seed IS NULL, CAST(et.seed AS UNSIGNED), t.name`, [id]);

    const [players] = await pool.execute(
      `SELECT r.team_id, p.id, p.handle, p.real_name, r.role
         FROM events e
         JOIN event_teams et       ON et.event_id = e.id
         JOIN roster_membership r  ON r.team_id = et.team_id
         JOIN players p            ON p.id = r.player_id
        WHERE e.id = ?
          AND r.joined_at <= e.start_date
          AND (r.left_at IS NULL OR r.left_at >= e.start_date)
        ORDER BY r.role = 'IGL' DESC, p.handle`, [id]);

    res.json(teams.map((t) => ({ ...t, players: players.filter((p) => p.team_id === t.id) })));
  } catch (err) {
    fail(res, err);
  }
};

// GET /events/:id/standings  -> stored procedure
exports.standings = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Event id must be a positive whole number.' });
  try {
    // CALL gives back [ [rows], info ] so the rows are in result[0]
    const [result] = await pool.execute('CALL event_standings(?)', [id]);
    res.json(result[0]);
  } catch (err) {
    fail(res, err);
  }
};

// GET /events/:id/leaderboard  -> best players of the event by average rating
exports.leaderboard = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Event id must be a positive whole number.' });
  try {
    const [rows] = await pool.execute(
      `SELECT p.id, p.handle, t.name AS team, COUNT(*) AS maps,
              ROUND(AVG(st.rating), 2) AS rating, ROUND(AVG(st.avg_score)) AS acs
         FROM player_game_stats st
         JOIN players p      ON p.id = st.player_id
         JOIN teams t        ON t.id = st.team_id
         JOIN match_games g  ON g.id = st.game_id
         JOIN matches m      ON m.id = g.match_id
         JOIN event_stages s ON s.id = m.stage_id
        WHERE s.event_id = ? AND st.rating IS NOT NULL
        GROUP BY p.id, p.handle, t.name
        ORDER BY rating DESC
        LIMIT 10`, [id]);
    res.json(rows.map((r) => ({ ...r, rating: Number(r.rating), acs: Number(r.acs) })));
  } catch (err) {
    fail(res, err);
  }
};

// GET /events/:id/bracket  -> every knockout stage of the event with its bracket matches
exports.bracket = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Event id must be a positive whole number.' });
  try {
    const [rows] = await pool.execute(
      `SELECT s.id AS stage_id, s.name AS stage, m.id, m.bracket_round, m.bracket_slot, m.format,
              m.status, m.scheduled_at, m.team1_score, m.team2_score,
              t1.name AS team1, t2.name AS team2, w.name AS winner
         FROM matches m
         JOIN event_stages s ON s.id = m.stage_id
         LEFT JOIN teams t1 ON t1.id = m.team1_id
         LEFT JOIN teams t2 ON t2.id = m.team2_id
         LEFT JOIN teams w  ON w.id = m.winner_team_id
        WHERE s.event_id = ? AND m.bracket_round IS NOT NULL
        ORDER BY s.id, m.bracket_round, m.bracket_slot`, [id]);

    // group the rows by stage
    const stages = [];
    for (const row of rows) {
      let st = stages.find((x) => x.stage_id === row.stage_id);
      if (!st) {
        st = { stage_id: row.stage_id, stage: row.stage, matches: [] };
        stages.push(st);
      }
      const { stage_id, stage, ...match } = row;
      st.matches.push(match);
    }
    // size of each bracket from its first round: 4 slots -> 3 rounds
    for (const st of stages) {
      const firstSlots = Math.max(1, ...st.matches.filter((m) => m.bracket_round === 1).map((m) => m.bracket_slot));
      st.first_round_slots = 2 ** Math.ceil(Math.log2(firstSlots));
      st.rounds = Math.log2(st.first_round_slots) + 1;
    }
    res.json(stages);
  } catch (err) {
    fail(res, err);
  }
};

// POST /events  { name, start_date, end_date? }
exports.create = async (req, res) => {
  const problem = checkEvent(req.body, false);
  if (problem) return res.status(400).json({ error: problem });
  try {
    const [r] = await pool.execute(
      'INSERT INTO events (name, start_date, end_date) VALUES (?, ?, ?)',
      [String(req.body.name).trim(), req.body.start_date, req.body.end_date || null]);
    res.status(201).json({ ok: true, id: r.insertId });
  } catch (err) {
    if (isCheckFailed(err)) return res.status(400).json({ error: 'End date cannot be before the start date.' });
    fail(res, err);
  }
};

// PATCH /events/:id  any of { name, start_date, end_date }
exports.update = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Event id must be a positive whole number.' });
  const problem = checkEvent(req.body, true);
  if (problem) return res.status(400).json({ error: problem });

  // only build SET from fields we allow
  const sets = [];
  const params = [];
  if (req.body.name !== undefined)       { sets.push('name = ?');       params.push(String(req.body.name).trim()); }
  if (req.body.start_date !== undefined) { sets.push('start_date = ?'); params.push(req.body.start_date); }
  if (req.body.end_date !== undefined)   { sets.push('end_date = ?');   params.push(req.body.end_date || null); }
  if (sets.length === 0) return res.status(400).json({ error: 'Nothing to update.' });

  try {
    params.push(id);
    const [r] = await pool.execute(`UPDATE events SET ${sets.join(', ')} WHERE id = ?`, params);
    if (r.affectedRows === 0) return res.status(404).json({ error: 'Event not found.' });
    res.json({ ok: true, id });
  } catch (err) {
    if (isCheckFailed(err)) return res.status(400).json({ error: 'End date cannot be before the start date.' });
    fail(res, err);
  }
};

// DELETE /events/:id  -> 409 if it still has stages or teams
exports.remove = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Event id must be a positive whole number.' });
  try {
    const [r] = await pool.execute('DELETE FROM events WHERE id = ?', [id]);
    if (r.affectedRows === 0) return res.status(404).json({ error: 'Event not found.' });
    res.json({ ok: true, id });
  } catch (err) {
    if (isFkInUse(err)) return res.status(409).json({ error: 'This event still has stages or teams. Remove them first.' });
    fail(res, err);
  }
};

// POST /events/:id/stages  { name, format? }
exports.addStage = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Event id must be a positive whole number.' });
  const name = String(req.body.name ?? '').trim();
  const format = String(req.body.format ?? '').trim();
  if (name.length < 1 || name.length > 50) return res.status(400).json({ error: 'Stage name must be 1-50 characters.' });
  if (format.length > 20) return res.status(400).json({ error: 'Format must be at most 20 characters.' });
  try {
    const [r] = await pool.execute(
      'INSERT INTO event_stages (event_id, name, format) VALUES (?, ?, ?)', [id, name, format || null]);
    res.status(201).json({ ok: true, id: r.insertId });
  } catch (err) {
    if (isFkMissing(err)) return res.status(404).json({ error: 'Event not found.' });
    fail(res, err);
  }
};

// DELETE /events/:id/stages/:stageId
exports.removeStage = async (req, res) => {
  const id = toId(req.params.id);
  const stageId = toId(req.params.stageId);
  if (!id || !stageId) return res.status(400).json({ error: 'Event id and stage id must be positive whole numbers.' });
  try {
    const [r] = await pool.execute('DELETE FROM event_stages WHERE id = ? AND event_id = ?', [stageId, id]);
    if (r.affectedRows === 0) return res.status(404).json({ error: 'Stage not found for this event.' });
    res.json({ ok: true });
  } catch (err) {
    if (isFkInUse(err)) return res.status(409).json({ error: 'This stage has matches. Delete its matches first.' });
    fail(res, err);
  }
};
// POST /events/:id/teams  { team_id, seed? }
exports.addTeam = async (req, res) => {
  const id = toId(req.params.id);
  const teamId = toId(req.body.team_id);
  if (!id || !teamId) return res.status(400).json({ error: 'Event id and team id must be positive whole numbers.' });
  try {
    await pool.execute(
      "INSERT INTO event_teams (event_id, team_id, seed, status) VALUES (?, ?, ?, 'active')",
      [id, teamId, req.body.seed ? String(req.body.seed) : null]);
    res.status(201).json({ ok: true });
  } catch (err) {
    if (isDuplicate(err)) return res.status(409).json({ error: 'This team is already in the event.' });
    if (isFkMissing(err)) return res.status(404).json({ error: 'Event or team not found.' });
    fail(res, err);
  }
};

// DELETE /events/:id/teams/:teamId
exports.removeTeam = async (req, res) => {
  const id = toId(req.params.id);
  const teamId = toId(req.params.teamId);
  if (!id || !teamId) return res.status(400).json({ error: 'Event id and team id must be positive whole numbers.' });
  try {
    const [r] = await pool.execute('DELETE FROM event_teams WHERE event_id = ? AND team_id = ?', [id, teamId]);
    if (r.affectedRows === 0) return res.status(404).json({ error: 'This team is not in the event.' });
    res.json({ ok: true });
  } catch (err) {
    fail(res, err);
  }
};
