const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/teamController');
const { canManage } = require('../middleware/auth');

router.get('/', ctrl.list);
router.get('/:id', ctrl.getOne);                 // team + roster, former players, matches, events
router.post('/', canManage, ctrl.create);
router.patch('/:id', canManage, ctrl.update);
router.delete('/:id', canManage, ctrl.remove);

module.exports = router;
