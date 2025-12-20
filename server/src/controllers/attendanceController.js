const { Attendance, Employee } = require('../models');

exports.create = async (req, res) => {
    try {
        const attendance = await Attendance.create(req.body);
        res.status(201).send(attendance);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.findAll = async (req, res) => {
    try {
        const { employeeId, startDate, endDate } = req.query;
        const where = {};

        if (employeeId) where.employeeId = employeeId;
        if (startDate && endDate) {
            where.attendanceDate = {
                [require('sequelize').Op.between]: [startDate, endDate]
            };
        }

        const attendance = await Attendance.findAll({
            where,
            include: [{ model: Employee, as: 'employee' }],
            order: [['attendanceDate', 'DESC']]
        });
        res.send(attendance);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const attendance = await Attendance.findByPk(req.params.id);
        if (!attendance) return res.status(404).send({ error: 'Attendance not found' });
        res.send(attendance);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        const attendance = await Attendance.findByPk(req.params.id);
        if (!attendance) return res.status(404).send({ error: 'Attendance not found' });

        await attendance.update(req.body);
        res.send(attendance);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const deleted = await Attendance.destroy({
            where: { attendanceId: req.params.id }
        });
        if (!deleted) return res.status(404).send({ error: 'Attendance not found' });
        res.send({ message: 'Attendance deleted successfully' });
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.markAttendance = async (req, res) => {
    try {
        const { employeeId, checkInTime, status } = req.body;
        const today = new Date().toISOString().split('T')[0];

        const [attendance, created] = await Attendance.findOrCreate({
            where: { employeeId, attendanceDate: today },
            defaults: { checkInTime, status }
        });

        if (!created) {
            await attendance.update({ checkInTime, status });
        }

        res.send(attendance);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.markCheckout = async (req, res) => {
    try {
        const { employeeId, checkOutTime } = req.body;
        const today = new Date().toISOString().split('T')[0];

        const attendance = await Attendance.findOne({
            where: { employeeId, attendanceDate: today }
        });

        if (!attendance) return res.status(404).send({ error: 'No check-in found for today' });

        await attendance.update({ checkOutTime });
        res.send(attendance);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};
