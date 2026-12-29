const express = require('express');
const router = express.Router();
const controller = require('../controllers/kandooraSettingController');

router.get('/kandoora', controller.show);
router.put('/kandoora', controller.update);
router.post('/kandoora/options', controller.addOption);

module.exports = router;
