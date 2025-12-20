// Generic CRUD controller factory for simple master data
const createController = (Model, modelName, primaryKey = 'id') => ({
    create: async (req, res) => {
        try {
            const record = await Model.create(req.body);
            res.status(201).send(record);
        } catch (error) {
            res.status(400).send({ error: error.message });
        }
    },

    findAll: async (req, res) => {
        try {
            const records = await Model.findAll();
            res.send(records);
        } catch (error) {
            res.status(500).send({ error: error.message });
        }
    },

    findOne: async (req, res) => {
        try {
            const record = await Model.findByPk(req.params.id);
            if (!record) return res.status(404).send({ error: `${modelName} not found` });
            res.send(record);
        } catch (error) {
            res.status(500).send({ error: error.message });
        }
    },

    update: async (req, res) => {
        try {
            const record = await Model.findByPk(req.params.id);
            if (!record) return res.status(404).send({ error: `${modelName} not found` });

            await record.update(req.body);
            res.send(record);
        } catch (error) {
            res.status(400).send({ error: error.message });
        }
    },

    delete: async (req, res) => {
        try {
            const where = {};
            where[primaryKey] = req.params.id;
            const deleted = await Model.destroy({ where });
            if (!deleted) return res.status(404).send({ error: `${modelName} not found` });
            res.send({ message: `${modelName} deleted successfully` });
        } catch (error) {
            res.status(500).send({ error: error.message });
        }
    }
});

module.exports = createController;
