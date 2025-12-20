const { Employee, User, Department, Designation, EmployeeSalaryDetail } = require('../models');

exports.create = async (req, res) => {
    try {
        const employee = await Employee.create(req.body);
        res.status(201).send(employee);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.findAll = async (req, res) => {
    try {
        const employees = await Employee.findAll({
            include: [
                { model: User, as: 'user' },
                { model: Department },
                { model: Designation },
                { model: EmployeeSalaryDetail, as: 'salaryDetails' }
            ],
            where: { isActive: true }
        });
        res.send(employees);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const employee = await Employee.findByPk(req.params.id, {
            include: [
                { model: User, as: 'user' },
                { model: Department },
                { model: Designation },
                { model: EmployeeSalaryDetail, as: 'salaryDetails' }
            ]
        });
        if (!employee) return res.status(404).send({ error: 'Employee not found' });
        res.send(employee);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        const employee = await Employee.findByPk(req.params.id);
        if (!employee) return res.status(404).send({ error: 'Employee not found' });

        await employee.update(req.body);
        res.send(employee);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const employee = await Employee.findByPk(req.params.id);
        if (!employee) return res.status(404).send({ error: 'Employee not found' });

        await employee.update({ isActive: false });
        res.send({ message: 'Employee deactivated successfully' });
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findByDepartment = async (req, res) => {
    try {
        const employees = await Employee.findAll({
            where: { departmentId: req.params.departmentId, isActive: true },
            include: [{ model: Designation }]
        });
        res.send(employees);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.addSalaryDetail = async (req, res) => {
    try {
        const salaryDetail = await EmployeeSalaryDetail.create({
            ...req.body,
            employeeId: req.params.id
        });
        res.status(201).send(salaryDetail);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};
