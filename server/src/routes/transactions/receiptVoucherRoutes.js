const express = require('express');
const router = express.Router();
const receiptVoucherController = require('../../controllers/transactions/receiptVoucherController');

router.post('/', receiptVoucherController.create);
router.get('/', receiptVoucherController.findAll);
router.get('/:id', receiptVoucherController.findOne);
router.put('/:id', receiptVoucherController.update);
router.delete('/:id', receiptVoucherController.delete);

module.exports = router;
