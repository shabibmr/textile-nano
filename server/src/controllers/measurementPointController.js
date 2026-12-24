const { Item, MeasurementPoint, TailorWorkOrderMeasurement } = require('../models');

function present(record) {
    return {
        point_id: record.pointId,
        item_id: record.itemId,
        point_name: record.pointName
    };
}

exports.create = async (req, res) => {
    try {
        const item = await Item.findByPk(req.params.itemId);
        if (!item) return res.status(404).send({ error: 'Item not found' });
        const pointName = typeof req.body.point_name === 'string' ? req.body.point_name.trim() : '';
        if (!pointName) return res.status(400).send({ error: 'point_name is required.' });
        const record = await MeasurementPoint.create({ itemId: item.itemId, pointName });
        res.status(201).send(present(record));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.findAll = async (req, res) => {
    try {
        const item = await Item.findByPk(req.params.itemId);
        if (!item) return res.status(404).send({ error: 'Item not found' });
        const records = await MeasurementPoint.findAll({
            where: { itemId: item.itemId },
            order: [['pointId', 'ASC']]
        });
        res.send(records.map(present));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        const record = await MeasurementPoint.findByPk(req.params.id);
        if (!record) return res.status(404).send({ error: 'Measurement point not found' });
        const pointName = typeof req.body.point_name === 'string' ? req.body.point_name.trim() : '';
        if (!pointName) return res.status(400).send({ error: 'point_name is required.' });
        await record.update({ pointName });
        res.send(present(record));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const record = await MeasurementPoint.findByPk(req.params.id);
        if (!record) return res.status(404).send({ error: 'Measurement point not found' });
        const used = await TailorWorkOrderMeasurement.count({ where: { pointId: record.pointId } });
        if (used > 0) {
            return res.status(409).send({ error: 'A measurement point that a tailor work order uses cannot be deleted.' });
        }
        await record.destroy();
        res.send({ message: 'Measurement point deleted successfully' });
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};
