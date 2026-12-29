'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const settings = require('../src/services/kandooraSettings');

test('field settings move forward one version and keep the Kandoora fields', () => {
    const current = settings.defaults();
    const fields = current.fields.map((field) =>
        field.id === 'hip' ? { ...field, enabled: false, required: false } : field);
    assert.equal(settings.fieldsUpdate(current, { field_version: 1, fields }).status, 409);
    const saved = settings.fieldsUpdate(current, { field_version: 2, fields });
    assert.equal(saved.next.field_version, 2);
    assert.equal(saved.next.fields.find((field) => field.id === 'hip').enabled, false);
    assert.equal(settings.fieldsUpdate(current, {
        field_version: 2,
        fields: fields.map((field) => ({ ...field, enabled: false }))
    }).status, 400);
});

test('a custom style option is stored and then accepted on a measurement', () => {
    const current = settings.defaults();
    assert.equal(settings.addOption(current, { group_id: 'hat', label: 'Fez' }).status, 400);
    assert.equal(settings.addOption(current, { group_id: 'neck', label: 'Stand collar' }).status, 400);
    const added = settings.addOption(current, { group_id: 'neck', label: 'Mandarin' });
    assert.equal(added.next.catalogue_version, 2);
    assert.deepEqual(added.next.custom_options, [
        { group_id: 'neck', id: 'custom_mandarin', label: 'Mandarin' }
    ]);
    assert.equal(settings.styleError({ neck: 'custom_mandarin' }, added.next.custom_options), null);
    assert.match(settings.styleError({ neck: 'custom_mandarin' }, []), /unknown/);
    assert.match(settings.styleError({ hat: 'round' }, added.next.custom_options), /unknown/);
    const again = settings.addOption(added.next, { group_id: 'neck', label: 'Mandarin' });
    assert.equal(again.status, 400);
});

test('stitching prices replace the shop list', () => {
    const current = settings.defaults();
    const stitching = [{ id: 'basic', name: 'Basic stitching', base_price: 7500, description: '' }];
    assert.equal(settings.stitchingUpdate(current, { stitching_version: 1, stitching }).status, 409);
    const saved = settings.stitchingUpdate(current, { stitching_version: 2, stitching });
    assert.equal(saved.next.stitching_version, 2);
    assert.equal(saved.next.stitching[0].base_price, 7500);
    assert.equal(settings.stitchingUpdate(current, { stitching_version: 2, stitching: [] }).status, 400);
});
