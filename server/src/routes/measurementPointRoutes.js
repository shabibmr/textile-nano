const express = require('express');
const router = express.Router({ mergeParams: true });
const controller = require('../controllers/measurementPointController');

router.get('/', controller.findAll);
router.post('/', controller.create);

module.exports = router;
