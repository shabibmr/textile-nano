const express = require('express');
const router = express.Router();
const purchaseOrderController = require('../../controllers/transactions/purchaseOrderController');

router.post('/', purchaseOrderController.create);
router.get('/', purchaseOrderController.findAll);
router.get('/:id', purchaseOrderController.findOne);
router.put('/:id', purchaseOrderController.update);
router.delete('/:id', purchaseOrderController.delete);

module.exports = router;
