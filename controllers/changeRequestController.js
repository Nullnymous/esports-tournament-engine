const pool = require('../db');
const { toId, fail } = require('../utils/http');

exports.list = async (req, res) => {
  const isAdmin = req.session.user.role === 'admin';
  const where = isAdmin ? 'e.organizer_id = ?' : 'r.requester_id = ?';
  try {
    const [rows] = await pool.execute(
      `SELECT r.id, r.event_id, e.name AS event, r.requester_id, u.username AS requester,
              r.message, r.status, r.response, r.created_at, r.responded_at
         FROM tournament_change_requests r
         JOIN events e ON e.id = r.event_id
         JOIN users u ON u.id = r.requester_id
        WHERE ${where}
        ORDER BY r.status = 'pending' DESC, r.created_at DESC`,
      [req.session.user.id]);
    res.json(rows);
  } catch (err) {
    fail(res, err);
  }
};

exports.create = async (req, res) => {
  const eventId = toId(req.params.id);
  if (!eventId) return res.status(400).json({ error: 'Event id must be a positive whole number.' });
  const message = String(req.body.message ?? '').trim();
  if (!message || message.length > 2000) {
    return res.status(400).json({ error: 'Request must be between 1 and 2000 characters.' });
  }
  try {
    const [events] = await pool.execute('SELECT organizer_id FROM events WHERE id = ?', [eventId]);
    if (!events.length) return res.status(404).json({ error: 'Event not found.' });
    if (!events[0].organizer_id) {
      return res.status(409).json({ error: 'This tournament does not have an organizer assigned yet.' });
    }
    const [result] = await pool.execute(
      'INSERT INTO tournament_change_requests (event_id, requester_id, message) VALUES (?, ?, ?)',
      [eventId, req.session.user.id, message]);
    res.status(201).json({ ok: true, id: result.insertId });
  } catch (err) {
    fail(res, err);
  }
};

exports.respond = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'Request id must be a positive whole number.' });
  const status = req.body.status;
  const response = String(req.body.response ?? '').trim();
  if (!['reviewed', 'declined'].includes(status)) {
    return res.status(400).json({ error: 'Status must be reviewed or declined.' });
  }
  if (response.length > 2000) return res.status(400).json({ error: 'Response must be at most 2000 characters.' });

  try {
    const [result] = await pool.execute(
      `UPDATE tournament_change_requests r
         JOIN events e ON e.id = r.event_id
          SET r.status = ?, r.response = ?, r.responded_at = CURRENT_TIMESTAMP
        WHERE r.id = ? AND e.organizer_id = ? AND r.status = 'pending'`,
      [status, response || null, id, req.session.user.id]);
    if (!result.affectedRows) {
      const [rows] = await pool.execute(
        `SELECT r.status, e.organizer_id
           FROM tournament_change_requests r JOIN events e ON e.id = r.event_id
          WHERE r.id = ?`, [id]);
      if (!rows.length) return res.status(404).json({ error: 'Request not found.' });
      if (Number(rows[0].organizer_id) !== Number(req.session.user.id)) {
        return res.status(403).json({ error: 'Only this tournament organizer can respond.' });
      }
      return res.status(409).json({ error: 'This request has already been handled.' });
    }
    res.json({ ok: true, id, status });
  } catch (err) {
    fail(res, err);
  }
};
