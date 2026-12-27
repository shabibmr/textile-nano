const express = require('express');
const router = express.Router();
const controller = require('../controllers/contactController');
const measurements = require('../controllers/customerMeasurementController');

router.post('/', controller.create);
router.get('/', controller.findAll);
router.get('/customers', controller.findCustomers);
router.get('/vendors', controller.findVendors);
router.get('/:id/measurements', measurements.findAll);
router.post('/:id/measurements', measurements.create);
router.get('/:id', controller.findOne);
router.put('/:id', controller.update);
router.delete('/:id', controller.delete);

module.exports = router;
