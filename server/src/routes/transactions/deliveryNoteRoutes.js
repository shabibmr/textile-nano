const express = require('express');
const router = express.Router();
const deliveryNoteController = require('../../controllers/transactions/deliveryNoteController');

router.post('/', deliveryNoteController.create);
router.get('/', deliveryNoteController.findAll);
router.get('/:id', deliveryNoteController.findOne);
router.put('/:id', deliveryNoteController.update);
router.delete('/:id', deliveryNoteController.delete);

module.exports = router;
