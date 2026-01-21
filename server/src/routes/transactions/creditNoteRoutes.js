const express = require('express');
const router = express.Router();
const creditNoteController = require('../../controllers/transactions/creditNoteController');

router.post('/', creditNoteController.create);
router.get('/', creditNoteController.findAll);
router.get('/:id', creditNoteController.findOne);
router.put('/:id', creditNoteController.update);
router.delete('/:id', creditNoteController.delete);

module.exports = router;
