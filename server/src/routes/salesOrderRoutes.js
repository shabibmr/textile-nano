const express = require('express');
const router = express.Router();
const salesOrderController = require('../controllers/salesOrderController');
const auth = require('../middleware/auth');

router.post('/', auth, salesOrderController.create);
router.get('/', auth, salesOrderController.findAll);
router.get('/:id', auth, salesOrderController.findOne);
router.put('/:id', auth, salesOrderController.update);
router.delete('/:id', auth, salesOrderController.delete);

module.exports = router;
