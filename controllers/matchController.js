// controllers/matchController.js
const pool = require('../db');
const { toId, toCount, fail, isFkInUse, isFkMissing, isCheckFailed, isSignal, isDuplicate } = require('../utils/http');

const STATUSES = ['scheduled', 'live', 'finished'];
const FORMATS = ['BO1', 'BO3', 'BO5'];

function checkMatch(body, partial) {
  if (!partial) {
    if (!toId(body.stage_id)) return 'Please choose a stage.';
    if (!toId(body.team1_id) || !toId(body.team2_id)) return 'Please choose both teams.';
    if (Number(body.team1_id) === Number(body.team2_id)) return 'A team cannot play against itself.';
  }
  if (body.format !== undefined && !FORMATS.includes(body.format)) return 'Format must be BO1, BO3 or BO5.';
  // bracket position is optional, but round and slot go together
  const hasRound = body.bracket_round !== undefined && body.bracket_round !== null && body.bracket_round !== '';
  const hasSlot = body.bracket_slot !== undefined && body.bracket_slot !== null && body.bracket_slot !== '';
  if (hasRound !== hasSlot) return 'Give both the bracket round and the slot, or neither.';
  if (hasRound) {
    const r = toId(body.bracket_round);
    const sl = toId(body.bracket_slot);
    if (!r || r > 4) return 'Bracket round must be 1 to 4.';
    if (!sl || sl > 8) return 'Bracket slot must be 1 to 8.';
  }
  if (body.status !== undefined && !STATUSES.includes(body.status)) return 'Status must be scheduled, live or finished.';
  for (const f of ['team1_score', 'team2_score']) {
    if (body[f] !== undefined && (toCount(body[f]) === null || Number(body[f]) > 5)) {
      return 'Scores must be whole numbers from 0 to 5.';
    }
  }
  if (body.scheduled_at !== undefined && body.scheduled_at !== null && body.scheduled_at !== ''
      && !/^\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}(:\d{2})?$/.test(body.scheduled_at)) {
    return 'Time must look like 2026-11-08 18:00.';
  }
  return null;
}

// the trigger / CHECK errors -> friendly 400 messages
function dbProblem(err) {
  if (isSignal(err)) return err.sqlMessage;          // our own text from SIGNAL, safe to show
  if (isCheckFailed(err)) return 'A team cannot play against itself, and scores cannot be negative.';
  if (isDuplicate(err)) return 'That bracket round and slot already has a match in this stage.';
  return null;
}

async function requireStageOrganizer(stageId, userId, res) {
  try {
    const [rows] = await pool.execute(
      `SELECT e.organizer_id
         FROM event_stages s JOIN events e ON e.id = s.event_id
        WHERE s.id = ?`, [stageId]);
    if (!rows.length) {
      res.status(404).json({ error: 'Stage not found.' });
      return false;
    }
    if (Number(rows[0].organizer_id) !== Number(userId)) {
      res.status(403).json({ error: 'Only this tournament organizer can modify its matches.' });
      return false;
    }
    return true;
  } catch (err) {
    fail(res, err);
    return false;
  }
}

async function requireMatchOrganizer(matchId, userId, res) {
  try {
    const [rows] = await pool.execute(
      `SELECT e.organizer_id
         FROM matches m
         JOIN event_stages s ON s.id = m.stage_id
         JOIN events e ON e.id = s.event_id
        WHERE m.id = ?`, [matchId]);
    if (!rows.length) {
      res.status(404).json({ error: 'Match not found.' });
      return false;
    }
    if (Number(rows[0].organizer_id) !== Number(userId)) {
      res.status(403).json({ error: 'Only this tournament organizer can modify its matches.' });
      return false;
    }
    return true;
  } catch (err) {
    fail(res, err);
    return false;
  }
}

// GET /matches   GET /matches?event_id=1
exports.list = async (req, res) => {
  let sql = `SELECT m.id, m.stage_id, e.id AS event_id, e.name AS event, s.name AS stage, m.format,
                    m.team1_id, t1.name AS team1, m.team2_id, t2.name AS team2,
                    m.team1_score, m.team2_score, m.winner_team_id, w.name AS winner, m.status, m.scheduled_at,
                    m.bracket_round, m.bracket_slot
               FROM matches m
               JOIN event_stages s ON s.id = m.stage_id
               JOIN events e       ON e.id = s.event_id
               LEFT JOIN teams t1  ON t1.id = m.team1_id      -- NULL team = TBD in a bracket
               LEFT JOIN teams t2  ON t2.id = m.team2_id
               LEFT JOIN teams w   ON w.id = m.winner_team_id`;
  const params = [];
  if (req.query.event_id) {
    const eventId = toId(req.query.event_id);
    if (!eventId) return res.status(400).json({ error: 'event_id must be a positive whole number.' });
    sql += ' WHERE e.id = ?';
    params.push(eventId);
  }
  sql += ' ORDER BY m.scheduled_at IS NULL, m.scheduled_at, m.id';
  try {
    const [rows] = await pool.execute(sql, params);
    res.json(rows);
  } catch (err) {
    fail(res, err);
  }
};

// GET /matches/:id  -> match + maps + player stats
exports.getOne = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Match id must be a positive whole number.' });
  try {
    const [matches] = await pool.execute(
      `SELECT m.id, m.format, m.status, m.scheduled_at, m.team1_score, m.team2_score,
              m.team1_id, m.team2_id, t1.name AS team1, t2.name AS team2, w.name AS winner
         FROM matches m
         LEFT JOIN teams t1 ON t1.id = m.team1_id
         LEFT JOIN teams t2 ON t2.id = m.team2_id
         LEFT JOIN teams w ON w.id = m.winner_team_id
        WHERE m.id = ?`, [id]);
    if (matches.length === 0) return res.status(404).json({ error: 'Match not found.' });

    const [games] = await pool.execute(
      `SELECT g.id, g.map_name, g.team1_rounds, g.team2_rounds, t.name AS winner, g.duration_seconds
         FROM match_games g LEFT JOIN teams t ON t.id = g.winner_team_id
        WHERE g.match_id = ? ORDER BY g.id`, [id]);
    const [stats] = await pool.execute(
      `SELECT st.game_id, g.map_name, st.player_id, p.handle, st.team_id, t.name AS team,
              st.kills, st.deaths, st.assists, st.adr, st.headshot_percentage, st.avg_score, st.rating
         FROM player_game_stats st
         JOIN match_games g ON g.id = st.game_id
         JOIN players p     ON p.id = st.player_id
         JOIN teams t       ON t.id = st.team_id
        WHERE g.match_id = ?
        ORDER BY g.id, st.rating DESC`, [id]);

    res.json({ ...matches[0], games, stats });
  } catch (err) {
    fail(res, err);
  }
};

// GET /matches/:id/comments
exports.listComments = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Match id must be a positive whole number.' });
  try {
    const [rows] = await pool.execute(
      `SELECT c.id, c.body, c.created_at, u.id AS user_id,
              COALESCE(NULLIF(u.display_name, ''), u.username) AS author
         FROM match_comments c JOIN users u ON u.id = c.user_id
        WHERE c.match_id = ? ORDER BY c.created_at DESC, c.id DESC`, [id]);
    res.json(rows);
  } catch (err) { fail(res, err); }
};

// POST /matches/:id/comments { body } - only the signed-in user may create a comment
exports.addComment = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Match id must be a positive whole number.' });
  const body = String(req.body.body || '').trim();
  if (!body || body.length > 1000) {
    return res.status(400).json({ error: 'Comment must be between 1 and 1000 characters.' });
  }
  try {
    const [matches] = await pool.execute('SELECT id, status FROM matches WHERE id = ?', [id]);
    if (!matches.length) return res.status(404).json({ error: 'Match not found.' });
    if (matches[0].status !== 'finished') return res.status(400).json({ error: 'Comments are available after a match is finished.' });
    const [result] = await pool.execute('INSERT INTO match_comments (match_id, user_id, body) VALUES (?, ?, ?)',
      [id, req.session.user.id, body]);
    res.status(201).json({ id: result.insertId, body, author: req.session.user.display_name || req.session.user.username, created_at: new Date() });
  } catch (err) { fail(res, err); }
};

// DELETE /matches/:id/comments/:commentId - only the comment author may delete it
exports.deleteComment = async (req, res) => {
  const matchId = toId(req.params.id);
  const commentId = toId(req.params.commentId);
  if (!matchId || !commentId) return res.status(400).json({ error: 'Match and comment ids must be positive whole numbers.' });
  try {
    const [result] = await pool.execute(
      'DELETE FROM match_comments WHERE id = ? AND match_id = ? AND user_id = ?',
      [commentId, matchId, req.session.user.id]);
    if (!result.affectedRows) {
      const [rows] = await pool.execute('SELECT id FROM match_comments WHERE id = ? AND match_id = ?', [commentId, matchId]);
      if (!rows.length) return res.status(404).json({ error: 'Comment not found.' });
      return res.status(403).json({ error: 'You can only delete your own comments.' });
    }
    res.json({ ok: true, id: commentId });
  } catch (err) { fail(res, err); }
};

// POST /matches  { stage_id, team1_id, team2_id, format?, scheduled_at? }
exports.create = async (req, res) => {
  const problem = checkMatch(req.body, false);
  if (problem) return res.status(400).json({ error: problem });
  if (!await requireStageOrganizer(toId(req.body.stage_id), req.session.user.id, res)) return;
  try {
    const [participants] = await pool.execute(
      `SELECT COUNT(DISTINCT et.team_id) AS team_count
         FROM event_stages s
         JOIN event_teams et ON et.event_id = s.event_id
        WHERE s.id = ? AND et.team_id IN (?, ?)`,
      [toId(req.body.stage_id), toId(req.body.team1_id), toId(req.body.team2_id)]);
    if (Number(participants[0].team_count) !== 2) {
      return res.status(400).json({ error: 'Both teams must have joined this event before a match can be created.' });
    }

    const [r] = await pool.execute(
      `INSERT INTO matches (stage_id, team1_id, team2_id, format, status, scheduled_at, bracket_round, bracket_slot)
       VALUES (?, ?, ?, ?, 'scheduled', ?, ?, ?)`,
      [toId(req.body.stage_id), toId(req.body.team1_id), toId(req.body.team2_id),
       req.body.format || 'BO3', req.body.scheduled_at || null,
       toId(req.body.bracket_round), toId(req.body.bracket_slot)]);
    res.status(201).json({ ok: true, id: r.insertId });
  } catch (err) {
    const msg = dbProblem(err);
    if (msg) return res.status(400).json({ error: msg });
    if (isFkMissing(err)) return res.status(404).json({ error: 'Stage or team not found.' });
    fail(res, err);
  }
};

// PATCH /matches/:id  any of { team1_score, team2_score, status, format, scheduled_at }
// winner_team_id is NOT taken from the body - the trigger works it out
exports.update = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Match id must be a positive whole number.' });
  if (!await requireMatchOrganizer(id, req.session.user.id, res)) return;
  const problem = checkMatch(req.body, true);
  if (problem) return res.status(400).json({ error: problem });

  const sets = [];
  const params = [];
  if (req.body.team1_score !== undefined)  { sets.push('team1_score = ?');  params.push(Number(req.body.team1_score)); }
  if (req.body.team2_score !== undefined)  { sets.push('team2_score = ?');  params.push(Number(req.body.team2_score)); }
  if (req.body.status !== undefined)       { sets.push('status = ?');       params.push(req.body.status); }
  if (req.body.format !== undefined)       { sets.push('format = ?');       params.push(req.body.format); }
  if (req.body.scheduled_at !== undefined) { sets.push('scheduled_at = ?'); params.push(req.body.scheduled_at || null); }
  if (sets.length === 0) return res.status(400).json({ error: 'Nothing to update.' });

  // save the result and (for a bracket match) move the winner on, all or nothing
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    params.push(id);
    const [r] = await conn.execute(`UPDATE matches SET ${sets.join(', ')} WHERE id = ?`, params);
    if (r.affectedRows === 0) {
      await conn.rollback();
      return res.status(404).json({ error: 'Match not found.' });
    }
    if (req.body.status === 'finished') {
      await conn.execute('CALL advance_winner(?)', [id]);   // does nothing for group matches
    }
    await conn.commit();
    res.json({ ok: true, id });
  } catch (err) {
    await conn.rollback();
    const msg = dbProblem(err);
    if (msg) return res.status(400).json({ error: msg });
    fail(res, err);
  } finally {
    conn.release();
  }
};

// DELETE /matches/:id  -> 409 if maps were already recorded
exports.remove = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Match id must be a positive whole number.' });
  if (!await requireMatchOrganizer(id, req.session.user.id, res)) return;
  try {
    const [r] = await pool.execute('DELETE FROM matches WHERE id = ?', [id]);
    if (r.affectedRows === 0) return res.status(404).json({ error: 'Match not found.' });
    res.json({ ok: true, id });
  } catch (err) {
    if (isFkInUse(err)) return res.status(409).json({ error: 'This match already has maps recorded.' });
    fail(res, err);
  }
};

// ---------- results: maps + player stats ----------
const STAT_FIELDS = ['kills', 'deaths', 'assists', 'adr', 'headshot_percentage', 'avg_score', 'rating'];

// empty -> null, otherwise a number >= 0 (or 'bad')
function statValue(v) {
  if (v === undefined || v === null || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) && n >= 0 ? n : 'bad';
}

// returns an error message, or null if the games list is OK
function checkGames(games) {
  if (!Array.isArray(games) || games.length === 0) return 'Add at least one map.';
  if (games.length > 5) return 'A match has at most 5 maps.';
  for (const [i, g] of games.entries()) {
    const n = i + 1;
    const name = String(g.map_name ?? '').trim();
    if (name.length < 1 || name.length > 50) return `Map ${n}: enter a map name.`;
    const r1 = toCount(g.team1_rounds);
    const r2 = toCount(g.team2_rounds);
    if (r1 === null || r2 === null) return `Map ${n}: rounds must be whole numbers.`;
    if (r1 === r2) return `Map ${n}: a map cannot end in a draw.`;
    if (g.duration_seconds !== undefined && g.duration_seconds !== '' && toCount(g.duration_seconds) === null) {
      return `Map ${n}: length must be whole seconds.`;
    }
    const seen = new Set();
    for (const st of g.stats || []) {
      if (!toId(st.player_id)) return `Map ${n}: choose a player on every stats row.`;
      if (seen.has(Number(st.player_id))) return `Map ${n}: a player is listed twice.`;
      seen.add(Number(st.player_id));
      if (STAT_FIELDS.some((f) => statValue(st[f]) === 'bad')) return `Map ${n}: stats must be numbers 0 or more.`;
    }
  }
  return null;
}

// POST /matches/:id/result
// body: { games: [ { map_name, team1_rounds, team2_rounds, duration_seconds?,
//                    stats: [ { player_id, side: 1|2, kills, deaths, assists, adr, headshot_percentage, avg_score, rating } ] } ] }
// One transaction: replace the maps + stats, set the match score and status 'finished'
// (the trigger picks the winner), then move the winner on in a bracket.
exports.saveResult = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Match id must be a positive whole number.' });
  const games = req.body.games;
  const problem = checkGames(games);
  if (problem) return res.status(400).json({ error: problem });

  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    const [[m]] = await conn.execute(
      `SELECT m.id, m.team1_id, m.team2_id, e.organizer_id
         FROM matches m
         JOIN event_stages s ON s.id = m.stage_id
         JOIN events e ON e.id = s.event_id
        WHERE m.id = ? FOR UPDATE`, [id]);
    if (!m) {
      await conn.rollback();
      return res.status(404).json({ error: 'Match not found.' });
    }
    if (Number(m.organizer_id) !== Number(req.session.user.id)) {
      await conn.rollback();
      return res.status(403).json({ error: 'Only this tournament organizer can modify its results.' });
    }
    if (!m.team1_id || !m.team2_id) {
      await conn.rollback();
      return res.status(400).json({ error: 'Both teams must be known before a result can be saved.' });
    }

    // remove the old result first (stats point at games, so stats go first)
    await conn.execute(
      'DELETE st FROM player_game_stats st JOIN match_games g ON g.id = st.game_id WHERE g.match_id = ?', [id]);
    await conn.execute('DELETE FROM match_games WHERE match_id = ?', [id]);

    let maps1 = 0;
    let maps2 = 0;
    for (const g of games) {
      const r1 = toCount(g.team1_rounds);
      const r2 = toCount(g.team2_rounds);
      const winner = r1 > r2 ? m.team1_id : m.team2_id;
      if (r1 > r2) maps1++; else maps2++;
      const [gr] = await conn.execute(
        `INSERT INTO match_games (match_id, map_name, team1_rounds, team2_rounds, winner_team_id, duration_seconds)
         VALUES (?, ?, ?, ?, ?, ?)`,
        [id, String(g.map_name).trim(), r1, r2, winner, toCount(g.duration_seconds)]);
      for (const st of g.stats || []) {
        const teamId = Number(st.side) === 2 ? m.team2_id : m.team1_id;
        await conn.execute(
          `INSERT INTO player_game_stats
             (game_id, player_id, team_id, kills, deaths, assists, adr, headshot_percentage, avg_score, rating)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
          [gr.insertId, toId(st.player_id), teamId,
           statValue(st.kills) ?? 0, statValue(st.deaths) ?? 0, statValue(st.assists) ?? 0,
           statValue(st.adr), statValue(st.headshot_percentage), statValue(st.avg_score), statValue(st.rating)]);
      }
    }

    // score in maps; the trigger sets winner_team_id (and refuses a draw)
    await conn.execute(
      "UPDATE matches SET team1_score = ?, team2_score = ?, status = 'finished' WHERE id = ?", [maps1, maps2, id]);
    await conn.execute('CALL advance_winner(?)', [id]);
    await conn.commit();
    res.json({ ok: true, team1_score: maps1, team2_score: maps2 });
  } catch (err) {
    await conn.rollback();
    const msg = dbProblem(err);
    if (msg) return res.status(400).json({ error: msg });
    if (isFkMissing(err)) return res.status(404).json({ error: 'A player in the stats was not found.' });
    fail(res, err);
  } finally {
    conn.release();
  }
};
