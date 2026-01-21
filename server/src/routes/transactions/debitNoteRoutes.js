const express = require('express');
const router = express.Router();
const debitNoteController = require('../../controllers/transactions/debitNoteController');

router.post('/', debitNoteController.create);
router.get('/', debitNoteController.findAll);
router.get('/:id', debitNoteController.findOne);
router.put('/:id', debitNoteController.update);
router.delete('/:id', debitNoteController.delete);

module.exports = router;
