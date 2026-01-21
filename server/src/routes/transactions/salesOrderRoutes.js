const express = require('express');
const router = express.Router();
const salesOrderController = require('../../controllers/transactions/salesOrderController');

// Sales Order CRUD routes
router.post('/', salesOrderController.create);
router.get('/', salesOrderController.findAll);
router.get('/:id', salesOrderController.findOne);
router.put('/:id', salesOrderController.update);
router.delete('/:id', salesOrderController.delete);

module.exports = router;
