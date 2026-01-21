const express = require('express');
const router = express.Router();
const paymentVoucherController = require('../../controllers/transactions/paymentVoucherController');

router.post('/', paymentVoucherController.create);
router.get('/', paymentVoucherController.findAll);
router.get('/:id', paymentVoucherController.findOne);
router.put('/:id', paymentVoucherController.update);
router.delete('/:id', paymentVoucherController.delete);

module.exports = router;
