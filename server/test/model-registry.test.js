'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');

test('models register without duplicate aliases and use the shared database connection', async () => {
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
