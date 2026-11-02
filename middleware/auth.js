// middleware/auth.js - runs before the controller: are you logged in? is your role allowed?
//   developer : manage users + request tournament changes
//   admin     : manage tournaments, teams, players, matches
//   user      : read only

// 401 = we don't know who you are
function requireLogin(req, res, next) {
  if (!req.session.user) {
    return res.status(401).json({ error: 'Please log in first.' });
  }
  next();
}

// 403 = we know who you are, but your role can't do this
// usage:  router.post('/', requireRole('admin'), ctrl.create);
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

// the role groups used by routers
const adminOnly = requireRole('admin');
const canManage = adminOnly;
const devOnly = requireRole('developer');
const adminOrDeveloper = requireRole('admin', 'developer');

module.exports = { requireLogin, requireRole, canManage, adminOnly, devOnly, adminOrDeveloper };
