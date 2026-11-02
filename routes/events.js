const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/eventController');
const requests = require('../controllers/changeRequestController');
const { adminOnly, devOnly, adminOrDeveloper } = require('../middleware/auth');

// anyone can read
router.get('/', ctrl.list);
router.get('/manage', adminOrDeveloper, ctrl.managementList);
router.get('/organizers', devOnly, ctrl.organizers);
router.get('/:id', ctrl.getOne);                 // event + its stages + its teams
router.get('/:id/teams', ctrl.teams);            // teams + seed + players at the event date
router.get('/:id/standings', ctrl.standings);    // CALL event_standings(?)
router.get('/:id/bracket', ctrl.bracket);        // knockout bracket of the event
router.get('/:id/leaderboard', ctrl.leaderboard); // top players by rating
router.get('/:id/player-stats', ctrl.playerStats); // tournament totals and averages
router.post('/:id/requests', devOnly, requests.create);

// Admins can manage only events they organize. Developers can assign an organizer
// to legacy events, but must request changes to an organized event.
router.patch('/:id/organizer', devOnly, ctrl.assignOrganizer);
router.post('/', adminOnly, ctrl.create);
router.patch('/:id', adminOnly, ctrl.update);
router.delete('/:id', adminOnly, ctrl.remove);
router.post('/:id/stages', adminOnly, ctrl.addStage);
router.delete('/:id/stages/:stageId', adminOnly, ctrl.removeStage);
router.post('/:id/teams', adminOnly, ctrl.addTeam);
router.delete('/:id/teams/:teamId', adminOnly, ctrl.removeTeam);

module.exports = router;
