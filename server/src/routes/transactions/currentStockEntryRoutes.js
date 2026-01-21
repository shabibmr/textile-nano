const express = require('express');
const router = express.Router();
const currentStockEntryController = require('../../controllers/transactions/currentStockEntryController');

router.post('/', currentStockEntryController.create);
router.get('/', currentStockEntryController.findAll);
router.get('/:id', currentStockEntryController.findOne);
router.put('/:id', currentStockEntryController.update);
router.delete('/:id', currentStockEntryController.delete);

module.exports = router;
