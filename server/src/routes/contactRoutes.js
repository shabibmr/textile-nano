const express = require('express');
const router = express.Router();
const contactController = require('../controllers/contactController');
const auth = require('../middleware/auth');

router.post('/', auth, contactController.create);
router.get('/', auth, contactController.findAll);
router.get('/:id', auth, contactController.findOne);
router.put('/:id', auth, contactController.update);
router.delete('/:id', auth, contactController.delete);

module.exports = router;
