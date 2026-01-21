const express = require('express');
const router = express.Router();
const stockIssueRequestController = require('../../controllers/transactions/stockIssueRequestController');

router.post('/', stockIssueRequestController.create);
router.get('/', stockIssueRequestController.findAll);
router.get('/:id', stockIssueRequestController.findOne);
router.put('/:id', stockIssueRequestController.update);
router.delete('/:id', stockIssueRequestController.delete);

module.exports = router;
