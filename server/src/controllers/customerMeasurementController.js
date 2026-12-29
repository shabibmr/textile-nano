const { Contact, CustomerMeasurement } = require('../models');
const { styleError } = require('../services/kandooraSettings');
const { readSettings } = require('./kandooraSettingController');

function present(record) {
    return {
        id: record.revisionUid,
        template_id: record.templateId,
        template_version: record.templateVersion,
        catalogue_version: record.catalogueVersion,
        values: JSON.parse(record.fieldValues),
        style: JSON.parse(record.style),
        stitching: JSON.parse(record.stitching),
        notes: record.notes,
        created_at: record.createdOn
    };
}

const text = (value) => typeof value === 'string' && value.trim() !== '';
const object = (value) => value !== null && typeof value === 'object' && !Array.isArray(value);

function invalid(body, customOptions) {
    const { id, template_id: templateId, template_version: version, values, style, stitching, notes } = body;
    if (!text(id) || id.length > 36) return 'id is required.';
    if (!text(templateId) || templateId !== 'kandoora' || !Number.isInteger(version) || version < 1) {
        return 'A Kandoora template is required.';
    }
    const valid = Array.isArray(values) && values.length > 0 && values.every((row) => object(row) &&
        text(row.field_id) && text(row.label) &&
        Number.isInteger(row.micrometres) && row.micrometres > 0 && row.micrometres <= 10000000);
    if (!valid) return 'Each measurement needs a field, a label and a positive length.';
    if (new Set(values.map((row) => row.field_id)).size !== values.length) return 'Each field can be recorded once.';
    if (new Set(values.map((row) => row.label.trim().toLowerCase())).size !== values.length) {
        return 'Each field name can be used once.';
    }
    const styleProblem = styleError(style, customOptions);
    if (styleProblem) return styleProblem;
    if (!Array.isArray(stitching) || !stitching.every((row) => object(row) &&
        text(row.id) && text(row.name) && Number.isInteger(row.base_price) && row.base_price >= 0)) {
        return 'stitching must be a list of services.';
    }
    if (typeof notes !== 'string') return 'notes must be text.';
    return null;
}

exports.findAll = async (req, res) => {
    try {
        const contact = await Contact.findByPk(req.params.id);
        if (!contact) return res.status(404).send({ error: 'Contact not found' });
        const records = await CustomerMeasurement.findAll({
            where: { contactId: contact.contactId },
            order: [['id', 'DESC']]
        });
        res.send(records.map(present));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.create = async (req, res) => {
    try {
        const contact = await Contact.findByPk(req.params.id);
        if (!contact) return res.status(404).send({ error: 'Contact not found' });
        const body = req.body || {};
        let customOptions = [];
        let catalogueVersion = 1;
        try {
            const shop = await readSettings();
            customOptions = shop.custom_options;
            catalogueVersion = shop.catalogue_version;
        } catch (error) {
            // The settings table is added by scripts/migrate-kandoora-settings.js.
            // Until then, only the built-in style options are accepted.
            const missing = error?.parent?.code === 'ER_NO_SUCH_TABLE' ||
                /kandoora_settings/i.test(error.message || '');
            if (!missing) throw error;
        }
        const problem = invalid(body, customOptions);
        if (problem) return res.status(400).send({ error: problem });
        const record = await CustomerMeasurement.create({
            revisionUid: body.id,
            contactId: contact.contactId,
            templateId: body.template_id,
            templateVersion: body.template_version,
            catalogueVersion,
            fieldValues: JSON.stringify(body.values),
            style: JSON.stringify(body.style),
            stitching: JSON.stringify(body.stitching),
            notes: body.notes,
            createdBy: req.user.userId
        });
        res.status(201).send(present(record));
    } catch (error) {
        if (error.name === 'SequelizeUniqueConstraintError') {
            return res.status(409).send({ error: 'This measurement was already saved.' });
        }
        res.status(400).send({ error: error.message });
    }
};
