const express = require('express');
const router = express.Router();
const controller = require('../controllers/purchaseOrderController');

// Create a new purchase order
router.post('/', controller.create);

// Retrieve all purchase orders
router.get('/', controller.findAll);

// Retrieve a single purchase order by id
router.get('/:id', controller.findOne);

// Update a purchase order by id
router.put('/:id', controller.update);

// Delete a purchase order by id
router.delete('/:id', controller.delete);

module.exports = router;
