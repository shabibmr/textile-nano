const express = require('express');
const router = express.Router();
const receiptNoteController = require('../../controllers/transactions/receiptNoteController');

router.post('/', receiptNoteController.create);
router.get('/', receiptNoteController.findAll);
router.get('/:id', receiptNoteController.findOne);
router.put('/:id', receiptNoteController.update);
router.delete('/:id', receiptNoteController.delete);

module.exports = router;
