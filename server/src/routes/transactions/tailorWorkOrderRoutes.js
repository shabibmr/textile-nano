const express = require('express');
const router = express.Router();
const auth = require('../../middleware/auth');
const controller = require('../../controllers/transactions/tailorWorkOrderController');

router.use(auth);
router.post('/', controller.create);
router.get('/', controller.findAll);
router.get('/:id', controller.findOne);

module.exports = router;
