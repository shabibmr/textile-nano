const express = require('express');
const router = express.Router();
const salesVoucherController = require('../../controllers/transactions/salesVoucherController');

// Sales Voucher (Invoice) CRUD routes
router.post('/', salesVoucherController.create);
router.get('/', salesVoucherController.findAll);
router.get('/:id', salesVoucherController.findOne);
router.put('/:id', salesVoucherController.update);
router.delete('/:id', salesVoucherController.delete);

module.exports = router;
