'use strict';

// One Kandoora setup for the shop: which measurement fields are used, which
// style options the shop added, and the stitching price list.
const FIELD_SPEC = [
    ['length', true],
    ['neck', true],
    ['chest', true],
    ['waist', true],
    ['hip', true],
    ['sleeve', true],
    ['cuff', true],
    ['hem', true],
    ['shoulder', true],
    ['armhole', true],
    ['backLength', false]
];

const BUILTIN_OPTIONS = {
    neck: [
        { id: 'round_slit', label: 'Round slit' },
        { id: 'round_buttons', label: 'Round buttons' },
        { id: 'stand_collar', label: 'Stand collar' }
    ],
    sleeve: [
        { id: 'plain', label: 'Plain' },
        { id: 'button_cuff', label: 'Button cuff' },
        { id: 'open', label: 'Open sleeve' }
    ],
    pocket: [
        { id: 'side', label: 'Side pocket' },
        { id: 'chest', label: 'Chest pocket' },
        { id: 'both', label: 'Side + chest' },
        { id: 'none', label: 'No pocket' }
    ],
    tassel: [
        { id: 'removable', label: 'Removable' },
        { id: 'fixed', label: 'Fixed' },
        { id: 'none', label: 'No tassel' }
    ]
};

const DEFAULT_STITCHING = [
    { id: 'basic', name: 'Basic stitching', base_price: 5000, description: '' },
    { id: 'premium', name: 'Premium stitching', base_price: 12000, description: '' },
    { id: 'embroidery', name: 'Embroidery add-on', base_price: 8000, description: '' }
];

const text = (value) => typeof value === 'string' && value.trim() !== '';

function defaults() {
    return {
        field_version: 1,
        fields: FIELD_SPEC.map(([id, required]) => ({ id, enabled: true, required })),
        catalogue_version: 1,
        custom_options: [],
        stitching_version: 1,
        stitching: DEFAULT_STITCHING.map((row) => ({ ...row }))
    };
}

function fail(status, error) {
    return { status, error };
}

function fieldsUpdate(current, body) {
    if (body.field_version !== current.field_version + 1) {
        return fail(409, 'Measurement fields changed. Reopen the editor.');
    }
    const rows = body.fields;
    const ids = FIELD_SPEC.map(([id]) => id);
    const valid = Array.isArray(rows) && rows.length === ids.length && rows.every((row, index) =>
        row && row.id === ids[index] && typeof row.enabled === 'boolean' && typeof row.required === 'boolean');
    if (!valid) return fail(400, 'Measurement fields do not match the Kandoora template.');
    if (!rows.some((row) => row.enabled)) return fail(400, 'At least one measurement field must stay on.');
    return {
        next: {
            ...current,
            field_version: current.field_version + 1,
            fields: rows.map((row) => ({ id: row.id, enabled: row.enabled, required: row.required }))
        }
    };
}

function optionId(taken, label) {
    let slug = label.trim().toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_+|_+$/g, '');
    if (!slug) slug = 'option';
    slug = slug.slice(0, 24);
    let id = `custom_${slug}`;
    let n = 2;
    while (taken.has(id)) {
        id = `custom_${slug}_${n}`;
        n += 1;
    }
    return id;
}

function addOption(current, body) {
    const groupId = body && body.group_id;
    const label = body && typeof body.label === 'string' ? body.label.trim() : '';
    const builtin = BUILTIN_OPTIONS[groupId];
    if (!builtin) return fail(400, 'Unknown style group.');
    if (!label || label.length > 40) return fail(400, 'Style option needs a name.');
    const existing = current.custom_options.filter((option) => option.group_id === groupId);
    const names = new Set([
        ...builtin.map((option) => option.label.toLowerCase()),
        ...existing.map((option) => option.label.toLowerCase())
    ]);
    if (names.has(label.toLowerCase())) return fail(400, 'That style option already exists.');
    const taken = new Set([
        ...builtin.map((option) => option.id),
        ...existing.map((option) => option.id)
    ]);
    const option = { group_id: groupId, id: optionId(taken, label), label };
    return {
        next: {
            ...current,
            catalogue_version: current.catalogue_version + 1,
            custom_options: [...current.custom_options, option]
        }
    };
}

function stitchingUpdate(current, body) {
    if (body.stitching_version !== current.stitching_version + 1) {
        return fail(409, 'Stitching prices changed. Reopen the editor.');
    }
    const rows = body.stitching;
    const valid = Array.isArray(rows) && rows.length > 0 && rows.length <= 20 && rows.every((row) =>
        row && text(row.id) && /^[a-z][a-z0-9_]{0,32}$/.test(row.id) &&
        text(row.name) && row.name.trim().length <= 40 &&
        Number.isInteger(row.base_price) && row.base_price >= 0 && row.base_price <= 100000000 &&
        (row.description === undefined || typeof row.description === 'string'));
    if (!valid) return fail(400, 'Each stitching service needs a name and a price.');
    if (new Set(rows.map((row) => row.id)).size !== rows.length) return fail(400, 'Each stitching service can be listed once.');
    return {
        next: {
            ...current,
            stitching_version: current.stitching_version + 1,
            stitching: rows.map((row) => ({
                id: row.id,
                name: row.name.trim(),
                base_price: row.base_price,
                description: typeof row.description === 'string' ? row.description : ''
            }))
        }
    };
}

function styleError(style, customOptions) {
    const allowed = {};
    for (const [group, options] of Object.entries(BUILTIN_OPTIONS)) {
        allowed[group] = options.map((option) => option.id);
    }
    for (const option of customOptions) {
        if (allowed[option.group_id]) allowed[option.group_id].push(option.id);
    }
    const object = style !== null && typeof style === 'object' && !Array.isArray(style);
    const known = object && Object.entries(style).every(([group, option]) =>
        Object.hasOwn(allowed, group) && allowed[group].includes(option));
    return known ? null : 'style has an unknown group or option.';
}

module.exports = {
    BUILTIN_OPTIONS,
    defaults,
    fieldsUpdate,
    addOption,
    stitchingUpdate,
    styleError
};
