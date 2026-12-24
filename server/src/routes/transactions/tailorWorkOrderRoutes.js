const express = require('express');
const router = express.Router();
const auth = require('../../middleware/auth');
const controller = require('../../controllers/transactions/tailorWorkOrderController');

router.use(auth);
router.post('/', controller.create);
router.get('/', controller.findAll);
router.post('/:id/status', controller.changeStatus);
router.post('/:id/advances', controller.addAdvance);
router.post('/:id/payments', controller.addTailorPayment);
router.put('/:id', controller.update);
router.get('/:id', controller.findOne);

module.exports = router;
