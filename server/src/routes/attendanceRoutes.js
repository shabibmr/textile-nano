const express = require('express');
const router = express.Router();
const controller = require('../controllers/attendanceController');

router.post('/', controller.create);
router.get('/', controller.findAll);
router.get('/:id', controller.findOne);
router.put('/:id', controller.update);
router.delete('/:id', controller.delete);
router.post('/check-in', controller.markAttendance);
router.post('/check-out', controller.markCheckout);

module.exports = router;
