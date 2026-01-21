const express = require('express');
const router = express.Router();
const journalRegisterController = require('../../controllers/transactions/journalRegisterController');

router.post('/', journalRegisterController.create);
router.get('/', journalRegisterController.findAll);
router.get('/:id', journalRegisterController.findOne);
router.put('/:id', journalRegisterController.update);
router.delete('/:id', journalRegisterController.delete);

module.exports = router;
