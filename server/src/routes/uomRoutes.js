const createRoutes = require('./createRoutes');
const createController = require('../controllers/genericController');
const { Uom } = require('../models');

module.exports = createRoutes(createController(Uom, 'Uom', 'uomId'));
