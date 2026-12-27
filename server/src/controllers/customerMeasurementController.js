const { Contact, CustomerMeasurement } = require('../models');

function present(record) {
    return {
        id: record.revisionUid,
        template_id: record.templateId,
        template_version: record.templateVersion,
        values: JSON.parse(record.fieldValues),
        style: JSON.parse(record.style),
        stitching: JSON.parse(record.stitching),
        notes: record.notes,
        created_at: record.createdOn
    };
}

// The style ids the app can draw; keep in step with kandoora_style.dart.
const STYLES = {
    neck: ['round_slit', 'round_buttons', 'stand_collar'],
    sleeve: ['plain', 'button_cuff', 'open'],
    pocket: ['side', 'chest', 'both', 'none'],
    tassel: ['removable', 'fixed', 'none']
};

const text = (value) => typeof value === 'string' && value.trim() !== '';
const object = (value) => value !== null && typeof value === 'object' && !Array.isArray(value);

function invalid(body) {
    const { id, template_id: templateId, template_version: version, values, style, stitching, notes } = body;
    if (!text(id) || id.length > 36) return 'id is required.';
    if (!text(templateId) || !Number.isInteger(version) || version < 1) return 'A template is required.';
    const valid = Array.isArray(values) && values.length > 0 && values.every((row) => object(row) &&
        text(row.field_id) && text(row.label) &&
        Number.isInteger(row.micrometres) && row.micrometres > 0 && row.micrometres <= 10000000);
    if (!valid) return 'Each measurement needs a field, a label and a positive length.';
    if (new Set(values.map((row) => row.field_id)).size !== values.length) return 'Each field can be recorded once.';
    if (new Set(values.map((row) => row.label.trim().toLowerCase())).size !== values.length) {
        return 'Each field name can be used once.';
    }
    const known = object(style) && Object.entries(style).every(([group, option]) =>
        Object.hasOwn(STYLES, group) && STYLES[group].includes(option));
    if (!known) return 'style has an unknown group or option.';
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
        const problem = invalid(body);
        if (problem) return res.status(400).send({ error: problem });
        const record = await CustomerMeasurement.create({
            revisionUid: body.id,
            contactId: contact.contactId,
            templateId: body.template_id,
            templateVersion: body.template_version,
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
