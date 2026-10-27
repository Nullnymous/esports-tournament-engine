const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/playerController');
const { canManage } = require('../middleware/auth');

router.get('/', ctrl.list);
router.get('/compare', ctrl.compare);            // ?a=1&b=2  (before /:id)
router.get('/:id', ctrl.getOne);                 // profile
router.post('/', canManage, ctrl.create);        // player + roster row in ONE transaction
router.patch('/:id', canManage, ctrl.update);
router.delete('/:id', canManage, ctrl.remove);
router.post('/:id/transfer', canManage, ctrl.transfer);   // move to another team (transaction)

module.exports = router;
