const express = require('express');
const router = express.Router();
const quotationsController = require('../../controllers/transactions/quotationsController');

router.post('/', quotationsController.create);
router.get('/', quotationsController.findAll);
router.get('/:id', quotationsController.findOne);
router.put('/:id', quotationsController.update);
router.delete('/:id', quotationsController.delete);

module.exports = router;
