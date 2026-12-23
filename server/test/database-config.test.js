'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { readDatabaseOptions } = require('../src/config/databaseOptions');

const config = {
    NODE_ENV: 'test', DB_HOST: '127.0.0.1', DB_NAME: 'algo_tailor_test',
    DB_USER: 'tailor_test', DB_PASSWORD: 'test-only-password'
};

test('MySQL connection is explicit with bounded timeout and default port', () => {
    const result = readDatabaseOptions(config);
    assert.equal(result.database, 'algo_tailor_test');
    assert.equal(result.username, 'tailor_test');
    assert.equal(result.options.dialect, 'mysql');
    assert.equal(result.options.port, 3306);
    assert.equal(result.options.logging, false);
    assert.equal(result.options.dialectOptions.connectTimeout, 10000);
});

test('no implicit host, database, username, or password', () => {
    for (const key of ['DB_HOST', 'DB_NAME', 'DB_USER', 'DB_PASSWORD']) {
        const env = { ...config };
        delete env[key];
        assert.throws(() => readDatabaseOptions(env), new RegExp(key));
    }
    assert.throws(() => readDatabaseOptions({ ...config, DB_PASSWORD: '' }), /DB_PASSWORD/);
});

test('root accounts and invalid ports or names are rejected', () => {
    assert.throws(() => readDatabaseOptions({ ...config, DB_USER: 'root' }), /dedicated/);
    assert.throws(() => readDatabaseOptions({ ...config, DB_NAME: 'bad;name' }), /DB_NAME/);
    for (const DB_PORT of ['', '0', '65536', '1e3', '-1']) {
        assert.throws(() => readDatabaseOptions({ ...config, DB_PORT }), /DB_PORT/);
    }
});

test('remote production requires verified TLS with no insecure opt-out', () => {
    const remote = { ...config, NODE_ENV: 'production', DB_HOST: 'db.example.invalid' };
    assert.throws(() => readDatabaseOptions(remote), /require DB_TLS/);
    const result = readDatabaseOptions({ ...remote, DB_TLS: 'true', DB_TLS_CA: 'example-ca' });
    assert.deepEqual(result.options.dialectOptions.ssl, { rejectUnauthorized: true, ca: 'example-ca' });
    assert.throws(() => readDatabaseOptions({ ...config, DB_TLS: 'maybe' }), /DB_TLS/);
    assert.throws(() => readDatabaseOptions({ ...config, DB_TLS_CA: 'example-ca' }), /DB_TLS_CA/);
    assert.doesNotThrow(() => readDatabaseOptions({ ...config, NODE_ENV: 'production' }));
});
