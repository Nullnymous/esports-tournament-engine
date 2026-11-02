const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/changeRequestController');
const { adminOnly, adminOrDeveloper } = require('../middleware/auth');

router.get('/', adminOrDeveloper, ctrl.list);
router.patch('/:id', adminOnly, ctrl.respond);

module.exports = router;
