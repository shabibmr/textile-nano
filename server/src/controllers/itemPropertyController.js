const { SkuProperty } = require('../models');

function present(record) {
    return { prop_id: record.propId, prop_name: record.propName };
}

function rejectValue(body, res) {
    if (body && Object.prototype.hasOwnProperty.call(body, 'value')) {
        res.status(400).send({ error: 'An item property has no value.' });
        return true;
    }
    return false;
}

function unique(error, res) {
    if (error.name === 'SequelizeUniqueConstraintError') {
        res.status(409).send({ error: 'An item property with that name already exists.' });
        return true;
    }
    return false;
}

exports.create = async (req, res) => {
    try {
        if (rejectValue(req.body, res)) return;
        const propName = typeof req.body.prop_name === 'string' ? req.body.prop_name.trim() : '';
        if (!propName) return res.status(400).send({ error: 'prop_name is required.' });
        const record = await SkuProperty.create({ propName });
        res.status(201).send(present(record));
    } catch (error) {
        if (unique(error, res)) return;
        res.status(400).send({ error: error.message });
    }
};

exports.findAll = async (_req, res) => {
    try {
        const records = await SkuProperty.findAll({ order: [['propId', 'ASC']] });
        res.send(records.map(present));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        if (rejectValue(req.body, res)) return;
        const record = await SkuProperty.findByPk(req.params.id);
        if (!record) return res.status(404).send({ error: 'Item property not found' });
        const propName = typeof req.body.prop_name === 'string' ? req.body.prop_name.trim() : '';
        if (!propName) return res.status(400).send({ error: 'prop_name is required.' });
        await record.update({ propName });
        res.send(present(record));
    } catch (error) {
        if (unique(error, res)) return;
        res.status(400).send({ error: error.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const deleted = await SkuProperty.destroy({ where: { propId: req.params.id } });
        if (!deleted) return res.status(404).send({ error: 'Item property not found' });
        res.send({ message: 'Item property deleted successfully' });
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};
