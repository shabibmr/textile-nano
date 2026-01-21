const express = require('express');
const router = express.Router();
const wastageEntriesController = require('../../controllers/transactions/wastageEntriesController');

router.post('/', wastageEntriesController.create);
router.get('/', wastageEntriesController.findAll);
router.get('/:id', wastageEntriesController.findOne);
router.put('/:id', wastageEntriesController.update);
router.delete('/:id', wastageEntriesController.delete);

module.exports = router;
