const express = require('express');
const router = express.Router();
const controller = require('../controllers/voucherController');

router.post('/', controller.create);
router.get('/', controller.findAll);
router.get('/:id', controller.findOne);
router.put('/:id', controller.update);
router.delete('/:id', controller.delete);
router.patch('/:id/approve', controller.approveVoucher);
router.patch('/:id/cancel', controller.cancelVoucher);

module.exports = router;
