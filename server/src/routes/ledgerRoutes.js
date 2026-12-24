const express = require('express');
const router = express.Router();
const controller = require('../controllers/ledgerController');

router.post('/', controller.create);
router.get('/', controller.findAll);
router.get('/bank-accounts', controller.findBankAccounts);
router.get('/cash-accounts', controller.findCashAccounts);
router.get('/group/:groupId', controller.findByGroup);
router.get('/:id/statement', controller.statement);
router.get('/:id', controller.findOne);
router.put('/:id', controller.update);
router.delete('/:id', controller.delete);

module.exports = router;
