const express = require('express');
const router = express.Router();
const godownTransferController = require('../../controllers/transactions/godownTransferController');

router.post('/', godownTransferController.create);
router.get('/', godownTransferController.findAll);
router.get('/:id', godownTransferController.findOne);
router.put('/:id', godownTransferController.update);
router.delete('/:id', godownTransferController.delete);

module.exports = router;
