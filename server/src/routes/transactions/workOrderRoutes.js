const express = require('express');
const router = express.Router();
const workOrderController = require('../../controllers/transactions/workOrderController');

router.post('/', workOrderController.create);
router.get('/', workOrderController.findAll);
router.get('/:id', workOrderController.findOne);
router.put('/:id', workOrderController.update);
router.delete('/:id', workOrderController.delete);

module.exports = router;
