const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/eventController');
const { canManage } = require('../middleware/auth');

// anyone can read
router.get('/', ctrl.list);
router.get('/:id', ctrl.getOne);                 // event + its stages + its teams
router.get('/:id/teams', ctrl.teams);            // teams + seed + players at the event date
router.get('/:id/standings', ctrl.standings);    // CALL event_standings(?)
router.get('/:id/bracket', ctrl.bracket);        // knockout bracket of the event
router.get('/:id/leaderboard', ctrl.leaderboard); // top players by rating

// admin / developer only
router.post('/', canManage, ctrl.create);
router.patch('/:id', canManage, ctrl.update);
router.delete('/:id', canManage, ctrl.remove);
router.post('/:id/stages', canManage, ctrl.addStage);
router.delete('/:id/stages/:stageId', canManage, ctrl.removeStage);
router.post('/:id/teams', canManage, ctrl.addTeam);
router.delete('/:id/teams/:teamId', canManage, ctrl.removeTeam);

module.exports = router;
