const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const auth = require('../middleware/auth');
const loginRateLimit = require('../middleware/loginRateLimit');

router.post('/register', authController.register);
router.post('/login', loginRateLimit(), authController.login);
router.get('/me', auth, authController.me);

module.exports = router;
