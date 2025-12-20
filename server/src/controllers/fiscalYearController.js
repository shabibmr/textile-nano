const { FiscalYear } = require('../models');

exports.create = async (req, res) => {
    try {
        const fiscalYear = await FiscalYear.create(req.body);
        res.status(201).send(fiscalYear);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.findAll = async (req, res) => {
    try {
        const fiscalYears = await FiscalYear.findAll({
            order: [['startDate', 'DESC']]
        });
        res.send(fiscalYears);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const fiscalYear = await FiscalYear.findByPk(req.params.id);
        if (!fiscalYear) return res.status(404).send({ error: 'Fiscal year not found' });
        res.send(fiscalYear);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findActive = async (req, res) => {
    try {
        const fiscalYear = await FiscalYear.findOne({
            where: { isActive: true }
        });
        if (!fiscalYear) return res.status(404).send({ error: 'No active fiscal year' });
        res.send(fiscalYear);
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        const fiscalYear = await FiscalYear.findByPk(req.params.id);
        if (!fiscalYear) return res.status(404).send({ error: 'Fiscal year not found' });

        await fiscalYear.update(req.body);
        res.send(fiscalYear);
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const deleted = await FiscalYear.destroy({
            where: { fiscalYearId: req.params.id }
        });
        if (!deleted) return res.status(404).send({ error: 'Fiscal year not found' });
        res.send({ message: 'Fiscal year deleted successfully' });
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};
