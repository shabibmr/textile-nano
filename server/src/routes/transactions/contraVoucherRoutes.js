const express = require('express');
const router = express.Router();
const contraVoucherController = require('../../controllers/transactions/contraVoucherController');

router.post('/', contraVoucherController.create);
router.get('/', contraVoucherController.findAll);
router.get('/:id', contraVoucherController.findOne);
router.put('/:id', contraVoucherController.update);
router.delete('/:id', contraVoucherController.delete);

module.exports = router;
