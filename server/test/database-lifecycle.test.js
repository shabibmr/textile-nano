'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { checkDatabase, readinessHandler, initializeEmptyDatabase } = require('../src/services/databaseLifecycle');

const isolatedEnv = { NODE_ENV: 'test', DB_NAME: 'algo_tailor_test', DB_ALLOW_SCHEMA_INIT: 'true' };

function fakeDatabase({ tables = [], connectionError, name = isolatedEnv.DB_NAME } = {}) {
    const calls = [];
    return {
        calls,
        config: { database: name },
        async authenticate() {
            calls.push('authenticate');
            if (connectionError) throw connectionError;
        },
        getQueryInterface() {
            return { async showAllTables() { calls.push('tables'); return tables; } };
        },
        async sync(options) { calls.push(['sync', options]); }
    };
}

function response() {
    return { code: undefined, body: undefined,
        status(code) { this.code = code; return this; },
        json(body) { this.body = body; return this; }
    };
}

test('runtime connection check does not synchronize or modify the schema', async () => {
    const db = fakeDatabase();
    await checkDatabase(db);
    assert.deepEqual(db.calls, ['authenticate']);
});

test('connection failure is not swallowed', async () => {
    const db = fakeDatabase({ connectionError: new Error('private details') });
    await assert.rejects(checkDatabase(db), /private details/);
    assert.deepEqual(db.calls, ['authenticate']);
});

test('readiness reports available database', async () => {
    const res = response();
    await readinessHandler(fakeDatabase())({}, res);
    assert.equal(res.code, 200);
    assert.deepEqual(res.body, { status: 'ready', database: 'available' });
});

test('readiness reports failure without disclosing connection details', async () => {
    const res = response();
    await readinessHandler(fakeDatabase({ connectionError: new Error('internal credential') }))({}, res);
    assert.equal(res.code, 503);
    assert.deepEqual(res.body, { status: 'not_ready', database: 'unavailable' });
});

test('initialization is explicitly guarded and never accesses production or unspecified databases', async () => {
    for (const env of [
        {},
        { ...isolatedEnv, NODE_ENV: 'production' },
        { ...isolatedEnv, DB_ALLOW_SCHEMA_INIT: 'false' },
        { ...isolatedEnv, DB_NAME: 'algo_tailor' },
        { ...isolatedEnv, DB_NAME: 'untrusted_test;DROP' },
    ]) {
        const db = fakeDatabase();
        await assert.rejects(initializeEmptyDatabase(db, env), /Schema initialization requires/);
        assert.deepEqual(db.calls, []);
    }
});

test('initialization rejects a configuration mismatch before connecting', async () => {
    const db = fakeDatabase({ name: 'different_test' });
    await assert.rejects(initializeEmptyDatabase(db, isolatedEnv), /does not match/);
    assert.deepEqual(db.calls, []);
});

test('non-empty database is not modified', async () => {
    const db = fakeDatabase({ tables: ['users'] });
    await assert.rejects(initializeEmptyDatabase(db, isolatedEnv), /empty database/);
    assert.deepEqual(db.calls, ['authenticate', 'tables']);
});

test('empty explicitly selected database receives non-destructive sync only', async () => {
    const db = fakeDatabase();
    await initializeEmptyDatabase(db, isolatedEnv);
    assert.deepEqual(db.calls, ['authenticate', 'tables', ['sync', { alter: false, force: false }]]);
});

test('failed connection does not attempt schema setup', async () => {
    const db = fakeDatabase({ connectionError: new Error('offline') });
    await assert.rejects(initializeEmptyDatabase(db, isolatedEnv), /offline/);
    assert.deepEqual(db.calls, ['authenticate']);
});
