const express = require('express');
const router = express.Router();
const controller = require('../controllers/employeeController');

router.post('/', controller.create);
router.get('/', controller.findAll);
router.get('/department/:departmentId', controller.findByDepartment);
router.get('/:id', controller.findOne);
router.put('/:id', controller.update);
router.delete('/:id', controller.delete);
router.post('/:id/salary', controller.addSalaryDetail);

module.exports = router;
