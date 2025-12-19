const express = require('express');
const router = express.Router();
const accountController = require('../controllers/accountController');
const auth = require('../middleware/auth');

router.post('/', auth, accountController.create);
router.get('/', auth, accountController.findAll);
router.get('/:id', auth, accountController.findOne);
router.put('/:id', auth, accountController.update);
router.delete('/:id', auth, accountController.delete);

module.exports = router;
