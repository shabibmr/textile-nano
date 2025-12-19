const express = require('express');
const router = express.Router();
const uomController = require('../controllers/uomController');
const auth = require('../middleware/auth');

router.post('/', auth, uomController.create);
router.get('/', auth, uomController.findAll);
router.get('/:id', auth, uomController.findOne);
router.put('/:id', auth, uomController.update);
router.delete('/:id', auth, uomController.delete);

module.exports = router;
