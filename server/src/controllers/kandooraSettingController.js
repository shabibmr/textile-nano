const { KandooraSetting } = require('../models');
const settings = require('../services/kandooraSettings');

function fromRow(row) {
    if (!row) return settings.defaults();
    return {
        field_version: row.fieldVersion,
        fields: JSON.parse(row.fields),
        catalogue_version: row.catalogueVersion,
        custom_options: JSON.parse(row.customOptions),
        stitching_version: row.stitchingVersion,
        stitching: JSON.parse(row.stitching)
    };
}

async function read() {
    return fromRow(await KandooraSetting.findByPk(1));
}

async function write(next) {
    const values = {
        id: 1,
        fieldVersion: next.field_version,
        fields: JSON.stringify(next.fields),
        catalogueVersion: next.catalogue_version,
        customOptions: JSON.stringify(next.custom_options),
        stitchingVersion: next.stitching_version,
        stitching: JSON.stringify(next.stitching)
    };
    const row = await KandooraSetting.findByPk(1);
    if (row) await row.update(values);
    else await KandooraSetting.create(values);
    return next;
}

exports.show = async (req, res) => {
    try {
        res.send(await read());
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        const current = await read();
        const body = req.body || {};
        let next = current;
        if (body.fields !== undefined || body.field_version !== undefined) {
            const result = settings.fieldsUpdate(next, body);
            if (result.error) return res.status(result.status).send({ error: result.error });
            next = result.next;
        }
        if (body.stitching !== undefined || body.stitching_version !== undefined) {
            const result = settings.stitchingUpdate(next, body);
            if (result.error) return res.status(result.status).send({ error: result.error });
            next = result.next;
        }
        if (next === current) return res.status(400).send({ error: 'Nothing to save.' });
        res.send(await write(next));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.addOption = async (req, res) => {
    try {
        const current = await read();
        const result = settings.addOption(current, req.body || {});
        if (result.error) return res.status(result.status).send({ error: result.error });
        res.status(201).send(await write(result.next));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.readSettings = read;
