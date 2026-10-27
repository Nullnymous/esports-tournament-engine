const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/userController');
const { devOnly } = require('../middleware/auth');

// developer only: every route in this file
router.use(devOnly);
router.get('/', ctrl.list);
router.patch('/:id/role', ctrl.changeRole);
router.delete('/:id', ctrl.remove);

module.exports = router;
