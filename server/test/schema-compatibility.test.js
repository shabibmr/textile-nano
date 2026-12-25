'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { inspectSchema } = require('../src/services/schemaCompatibility');

function model(table, attrs) {
    return { getTableName: () => table, rawAttributes: attrs };
}

function fakeDatabase(tables, descriptions) {
    const calls = [];
    return {
        calls,
        models: {
            Company: model('companies', {
                id: { field: 'company_id' },
                name: { field: 'company_name' },
                computed: { type: { key: 'VIRTUAL' } }
            }),
            Branch: model('branches', { id: { field: 'branch_id' }, companyId: { field: 'company_id' } })
        },
        async authenticate() { calls.push('authenticate'); },
        getQueryInterface() {
            return {
                async showAllTables() { calls.push('showAllTables'); return tables; },
                async describeTable(table) { calls.push('describe:' + table); return descriptions[table]; }
            };
        }
    };
}

test('schema check reports missing tables and physical columns without writes', async () => {
    const db = fakeDatabase(['companies'], { companies: { company_id: {} } });
    assert.deepEqual(await inspectSchema(db), {
        expectedTableCount: 2, existingTableCount: 1,
        missingTables: ['branches'], missingColumns: [{ table: 'companies', column: 'company_name' }],
        compatible: false
    });
    assert.deepEqual(db.calls, ['authenticate', 'showAllTables', 'describe:companies']);
});

test('all expected physical columns match, ignoring virtual and extra columns', async () => {
    const db = fakeDatabase(['companies', 'branches', 'legacy'], {
        companies: { company_id: {}, company_name: {}, old_column: {} },
        branches: { branch_id: {}, company_id: {} }
    });
    const result = await inspectSchema(db);
    assert.equal(result.compatible, true);
    assert.deepEqual(result.missingColumns, []);
    assert.deepEqual(result.missingTables, []);
});

test('voucher table names match the lowercase names stored by MySQL', async () => {
    const db = fakeDatabase(['sales_order_main'], {
        sales_order_main: { voucher_no: {} }
    });
    db.models = {
        SalesOrder: model('SALES_ORDER_Main', { voucherNo: { field: 'voucher_no' } })
    };
    const result = await inspectSchema(db);
    assert.equal(result.compatible, true);
    assert.deepEqual(db.calls, ['authenticate', 'showAllTables', 'describe:sales_order_main']);
});

test('no registered models fails before connecting', async () => {
    const db = fakeDatabase([], {});
    db.models = {};
    await assert.rejects(inspectSchema(db), /No models/);
    assert.deepEqual(db.calls, []);
});
