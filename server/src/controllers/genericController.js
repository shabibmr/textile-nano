// Generic CRUD controller factory for simple master data.
// Writes accept an attribute name or its physical column name.
// Responses use options.keys. Unspecified resources keep attribute names.
function attributeMap(Model) {
    const byKey = {};
    for (const [attr, def] of Object.entries(Model.rawAttributes)) {
        byKey[attr] = attr;
        if (def.field) byKey[def.field] = attr;
    }
    return byKey;
}

function fromSchemaBody(Model, body) {
    const byKey = attributeMap(Model);
    const data = {};
    for (const [key, value] of Object.entries(body || {})) {
        const attr = byKey[key];
        if (attr) data[attr] = value;
    }
    return data;
}

function schemaJson(record, keys = 'field') {
    if (!record || typeof record.get !== 'function') return record;
    const plain = record.get({ plain: true });
    const attributes = record.constructor.rawAttributes || {};
    const out = {};
    for (const [attr, def] of Object.entries(attributes)) {
        if (def.type?.key === 'VIRTUAL') continue;
        const value = plain[attr];
        if (keys === 'attribute' || keys === 'both') out[attr] = value;
        if (keys !== 'attribute') out[def.field || attr] = value;
    }
    if (keys === 'both') {
        for (const [key, value] of Object.entries(plain)) {
            if (!Object.prototype.hasOwnProperty.call(attributes, key)) out[key] = value;
        }
    }
    return out;
}

const createController = (Model, modelName, primaryKey = 'id', options = {}) => {
    const keys = options.keys || 'attribute';
    return {
    create: async (req, res) => {
        try {
            const record = await Model.create(fromSchemaBody(Model, req.body));
            res.status(201).send(schemaJson(record, keys));
        } catch (error) {
            res.status(400).send({ error: error.message });
        }
    },

    findAll: async (req, res) => {
        try {
            const records = await Model.findAll();
            res.send(records.map((record) => schemaJson(record, keys)));
        } catch (error) {
            res.status(500).send({ error: error.message });
        }
    },

    findOne: async (req, res) => {
        try {
            const record = await Model.findByPk(req.params.id);
            if (!record) return res.status(404).send({ error: `${modelName} not found` });
            res.send(schemaJson(record, keys));
        } catch (error) {
            res.status(500).send({ error: error.message });
        }
    },

    update: async (req, res) => {
        try {
            const record = await Model.findByPk(req.params.id);
            if (!record) return res.status(404).send({ error: `${modelName} not found` });

            await record.update(fromSchemaBody(Model, req.body));
            res.send(schemaJson(record, keys));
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
};
};

module.exports = createController;
module.exports.fromSchemaBody = fromSchemaBody;
module.exports.schemaJson = schemaJson;
