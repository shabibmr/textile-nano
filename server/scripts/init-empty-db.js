'use strict';

const { requireDisposableSchema, initializeEmptyDatabase } = require('../src/services/databaseLifecycle');

async function main() {
    require('dotenv').config();
    requireDisposableSchema(process.env);
    const sequelize = require('../src/config/database');
    try {
        require('../src/models');
        await initializeEmptyDatabase(sequelize);
        console.log('Empty development/test database initialized.');
    } finally {
        await sequelize.close();
    }
}

main().catch(() => {
    console.error('Schema initialization failed. Check the explicit disposable database configuration and schema.');
    process.exitCode = 1;
});
