'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

test('models register without duplicate aliases and use the shared database connection', async () => {
    // The registration-only test does not connect; provide synthetic settings.
    Object.assign(process.env, {
        DB_HOST: '127.0.0.1', DB_PORT: '3306', DB_NAME: 'algo_tailor_test',
        DB_USER: 'tailor_test', DB_PASSWORD: 'test-only-password',
        DB_TLS: 'false', DB_TLS_CA: '', NODE_ENV: 'test'
    });
    const sequelize = require('../src/config/database');
    try {
        const models = require('../src/models');
        assert.equal(models.sequelize, sequelize);
        assert.equal(models.Item.associations.batches.target, models.ItemBatch);
        assert.equal(models.Item.associations.stockBatches.target, models.BatchesMain);
    } finally {
        await sequelize.close();
    }
});
