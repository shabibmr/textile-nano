'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const loginRateLimit = require('../src/middleware/loginRateLimit');

test('login is limited to ten attempts a minute for each client', () => {
    let time = 0;
    const limit = loginRateLimit({ now: () => time });
    const attempt = (ip) => {
        let status = 200;
        const res = { set() {}, status(code) { status = code; return this; }, send() {} };
        limit({ ip }, res, () => {});
        return status;
    };

    for (let i = 0; i < 10; i++) assert.equal(attempt('a'), 200);
    assert.equal(attempt('a'), 429);
    assert.equal(attempt('b'), 200);
    time = 60 * 1000;
    assert.equal(attempt('a'), 200);
});

test('password hashes are left out of queries and serialized users', () => {
    // Loading the models needs connection settings, but opens no connection.
    process.env.DB_NAME ||= 'unused_test';
    process.env.DB_USER ||= 'unused';
    process.env.DB_PASSWORD ||= 'unused';
    const { User } = require('../src/models');
    assert.deepEqual(User.options.defaultScope.attributes.exclude, ['passwordHash']);
    const user = User.build({ username: 'u', passwordHash: 'secret' });
    assert.equal('passwordHash' in user.toJSON(), false);
});
