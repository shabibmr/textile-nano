const express = require('express');
const router = express.Router();
const controller = require('../controllers/contactController');

router.post('/', controller.create);
router.get('/', controller.findAll);
router.get('/customers', controller.findCustomers);
router.get('/vendors', controller.findVendors);
router.get('/:id', controller.findOne);
router.put('/:id', controller.update);
router.delete('/:id', controller.delete);

module.exports = router;
