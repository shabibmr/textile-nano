const express = require('express');
const router = express.Router();
const proformaController = require('../../controllers/transactions/proformaController');

router.post('/', proformaController.create);
router.get('/', proformaController.findAll);
router.get('/:id', proformaController.findOne);
router.put('/:id', proformaController.update);
router.delete('/:id', proformaController.delete);

module.exports = router;
