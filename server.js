// server.js - MatchPoint entry point
// browser -> express.json / session -> router -> middleware (login? role?) -> controller -> pool -> MySQL
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '.env') });
const express = require('express');
const session = require('express-session');

const app = express();
app.use(express.json());

app.use(session({
  secret: process.env.SESSION_SECRET || 'dev-only-secret',
  resave: false,
  saveUninitialized: false,
  cookie: { httpOnly: true, sameSite: 'lax', maxAge: 2 * 60 * 60 * 1000 },  // 2 hours
}));

app.use(express.static(path.join(__dirname, 'public')));

app.use('/auth', require('./routes/auth'));
app.use('/events', require('./routes/events'));
app.use('/teams', require('./routes/teams'));
app.use('/players', require('./routes/players'));
app.use('/matches', require('./routes/matches'));
app.use('/users', require('./routes/users'));
app.use('/requests', require('./routes/changeRequests'));

app.use((req, res) => res.status(404).json({ error: 'not found' }));

// last safety net for anything a controller didn't catch
app.use((err, req, res, next) => {
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ error: 'The request body is not valid JSON.' });
  }
  console.error(err);
  res.status(500).json({ error: 'Something went wrong. Please try again later.' });
});

const PORT = Number(process.env.PORT || 3000);
app.listen(PORT, () => console.log(`MatchPoint running on http://localhost:${PORT}`));
