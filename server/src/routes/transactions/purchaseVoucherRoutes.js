const express = require('express');
const router = express.Router();
const purchaseVoucherController = require('../../controllers/transactions/purchaseVoucherController');

router.post('/', purchaseVoucherController.create);
router.get('/', purchaseVoucherController.findAll);
router.get('/:id', purchaseVoucherController.findOne);
router.put('/:id', purchaseVoucherController.update);
router.delete('/:id', purchaseVoucherController.delete);

module.exports = router;
