const express = require('express');
const router = express.Router();
const salesVoucherController = require('../../controllers/transactions/salesVoucherController');
const { validateStockAvailability } = require('../../middleware/transactionValidator');

// Sales Voucher (Invoice) CRUD routes
router.post('/', validateStockAvailability, salesVoucherController.create);
router.get('/', salesVoucherController.findAll);
router.get('/:id', salesVoucherController.findOne);
router.put('/:id', salesVoucherController.update);
router.delete('/:id', salesVoucherController.delete);

module.exports = router;
