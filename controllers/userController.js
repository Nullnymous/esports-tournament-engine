// controllers/userController.js - developer only (see routes/users.js)
const pool = require('../db');
const { toId, fail } = require('../utils/http');

const ROLES = ['developer', 'admin', 'user'];

// GET /users  (never send password_hash)
exports.list = async (req, res) => {
  try {
    const [rows] = await pool.execute('SELECT id, username, role, created_at FROM users ORDER BY id');
    res.json(rows);
  } catch (err) {
    fail(res, err);
  }
};

// PATCH /users/:id/role  { role }
exports.changeRole = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'User id must be a positive whole number.' });
  if (!ROLES.includes(req.body.role)) return res.status(400).json({ error: 'Role must be developer, admin or user.' });
  if (id === req.session.user.id) return res.status(400).json({ error: 'You cannot change your own role.' });
  try {
    const [r] = await pool.execute('UPDATE users SET role = ? WHERE id = ?', [req.body.role, id]);
    if (r.affectedRows === 0) return res.status(404).json({ error: 'User not found.' });
    res.json({ ok: true, id, role: req.body.role });
  } catch (err) {
    fail(res, err);
  }
};

// DELETE /users/:id
exports.remove = async (req, res) => {
  const id = toId(req.params.id);
  if (!id) return res.status(400).json({ error: 'User id must be a positive whole number.' });
  if (id === req.session.user.id) return res.status(400).json({ error: 'You cannot delete your own account.' });
  try {
    const [r] = await pool.execute('DELETE FROM users WHERE id = ?', [id]);
    if (r.affectedRows === 0) return res.status(404).json({ error: 'User not found.' });
    res.json({ ok: true, id });
  } catch (err) {
    fail(res, err);
  }
};
