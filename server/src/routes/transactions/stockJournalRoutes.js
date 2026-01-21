const express = require('express');
const router = express.Router();
const stockJournalController = require('../../controllers/transactions/stockJournalController');

router.post('/', stockJournalController.create);
router.get('/', stockJournalController.findAll);
router.get('/:id', stockJournalController.findOne);
router.put('/:id', stockJournalController.update);
router.delete('/:id', stockJournalController.delete);

module.exports = router;
