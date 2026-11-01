const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/matchController');
const { canManage, requireLogin } = require('../middleware/auth');

// GET /matches?event_id=1
router.get('/', ctrl.list);
router.get('/:id', ctrl.getOne);                 // match + maps + player stats
router.get('/:id/comments', ctrl.listComments);
router.post('/:id/comments', requireLogin, ctrl.addComment);
router.delete('/:id/comments/:commentId', requireLogin, ctrl.deleteComment);
router.post('/', canManage, ctrl.create);
router.patch('/:id', canManage, ctrl.update);    // scores / status -> trigger sets the winner
router.post('/:id/result', canManage, ctrl.saveResult);  // maps + player stats, one transaction
router.delete('/:id', canManage, ctrl.remove);

module.exports = router;
