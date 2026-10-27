// middleware/auth.js - runs before the controller: are you logged in? is your role allowed?
//   developer : manage users + everything admin can do
//   admin     : manage events, teams, players, matches
//   user      : read only

// 401 = we don't know who you are
function requireLogin(req, res, next) {
  if (!req.session.user) {
    return res.status(401).json({ error: 'Please log in first.' });
  }
  next();
}

// 403 = we know who you are, but your role can't do this
// usage:  router.post('/', requireRole('admin', 'developer'), ctrl.create);
function requireRole(...roles) {
  return (req, res, next) => {
    if (!req.session.user) {
      return res.status(401).json({ error: 'Please log in first.' });
    }
    if (!roles.includes(req.session.user.role)) {
      return res.status(403).json({ error: 'You are not allowed to do that.' });
    }
    next();
  };
}

// the two groups we use in the routers
const canManage = requireRole('admin', 'developer');
const devOnly = requireRole('developer');

module.exports = { requireLogin, requireRole, canManage, devOnly };
