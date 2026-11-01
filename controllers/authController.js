// controllers/authController.js - register, log in, log out
const pool = require('../db');
const { hashPassword, verifyPassword } = require('../utils/passwords');
const { fail, isDuplicate } = require('../utils/http');
const { requireLogin } = require('../middleware/auth');

const USERNAME_RE = /^[a-zA-Z0-9_]{3,30}$/;

// POST /auth/register  { username, password }
// new accounts are always 'user' - only a developer can give a higher role
exports.register = async (req, res) => {
  const username = String(req.body.username || '').trim().toLowerCase();
  const password = String(req.body.password || '');

  if (!USERNAME_RE.test(username)) {
    return res.status(400).json({ error: 'Username must be 3-30 letters, numbers or _.' });
  }
  if (password.length < 8) {
    return res.status(400).json({ error: 'Password must be at least 8 characters.' });
  }

  try {
    const [r] = await pool.execute(
      "INSERT INTO users (username, display_name, password_hash, role) VALUES (?, ?, ?, 'user')",
      [username, username, hashPassword(password)]);
    res.status(201).json({ ok: true, id: r.insertId, username });
  } catch (err) {
    if (isDuplicate(err)) return res.status(409).json({ error: 'That username is already taken.' });
    fail(res, err);
  }
};

// POST /auth/login  { username, password }
exports.login = async (req, res) => {
  const username = String(req.body.username || '').trim().toLowerCase();
  const password = String(req.body.password || '');
  if (!username || !password) {
    return res.status(400).json({ error: 'Username and password are required.' });
  }

  try {
    const [rows] = await pool.execute(
      'SELECT id, username, display_name, profile_picture_url, password_hash, role FROM users WHERE username = ?',
      [username]);

    // same message for wrong username and wrong password
    if (rows.length === 0 || !verifyPassword(password, rows[0].password_hash)) {
      return res.status(401).json({ error: 'Username or password is incorrect.' });
    }

    const u = rows[0];
    // new session id at login, then remember the user (never the hash)
    req.session.regenerate((err) => {
      if (err) return fail(res, err);
      req.session.user = { id: u.id, username: u.username, display_name: u.display_name, profile_picture_url: u.profile_picture_url, role: u.role };
      res.json({ ok: true, user: req.session.user });
    });
  } catch (err) {
    fail(res, err);
  }
};

// POST /auth/logout
exports.logout = (req, res) => {
  req.session.destroy(() => {
    res.clearCookie('connect.sid');
    res.json({ ok: true });
  });
};

// GET /auth/me
exports.me = (req, res) => {
  res.json({ user: req.session.user || null });
};

// PATCH /auth/profile { display_name, profile_picture_url } - update the signed-in user's profile
exports.updateProfile = [requireLogin, async (req, res) => {
  const displayName = String(req.body.display_name || '').trim();
  const picture = String(req.body.profile_picture_url || '').trim();
  if (!displayName || displayName.length > 60) {
    return res.status(400).json({ error: 'Name must be between 1 and 60 characters.' });
  }
  if (picture.length > 2048) return res.status(400).json({ error: 'Profile picture URL is too long.' });
  if (picture) {
    try {
      const parsed = new URL(picture);
      if (parsed.protocol !== 'https:') throw new Error('invalid protocol');
    } catch (_) {
      return res.status(400).json({ error: 'Profile picture must be a valid HTTPS URL.' });
    }
  }
  try {
    await pool.execute('UPDATE users SET display_name = ?, profile_picture_url = ? WHERE id = ?',
      [displayName, picture || null, req.session.user.id]);
    req.session.user.display_name = displayName;
    req.session.user.profile_picture_url = picture || null;
    res.json({ ok: true, user: req.session.user });
  } catch (err) { fail(res, err); }
}];
