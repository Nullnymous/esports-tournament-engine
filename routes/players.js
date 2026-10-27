const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/playerController');
const { canManage } = require('../middleware/auth');

router.get('/', ctrl.list);
router.post('/', canManage, ctrl.create);        // player + roster row in ONE transaction
router.patch('/:id', canManage, ctrl.update);
router.delete('/:id', canManage, ctrl.remove);

module.exports = router;
