const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/authController');

// POST /auth/register  { username, password }  -> new account with role 'user'
// POST /auth/login     { username, password }
// POST /auth/logout
// GET  /auth/me        -> who is logged in (or null)
router.post('/register', ctrl.register);
router.post('/login', ctrl.login);
router.post('/logout', ctrl.logout);
router.get('/me', ctrl.me);
router.patch('/profile', ctrl.updateProfile);

module.exports = router;
