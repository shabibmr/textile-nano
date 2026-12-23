'use strict';

async function main() {
    const sequelize = require('../src/config/database');
    try {
        require('../src/models');
        const { inspectSchema } = require('../src/services/schemaCompatibility');
        const report = await inspectSchema(sequelize);
        console.log(JSON.stringify(report, null, 2));
        if (!report.compatible) process.exitCode = 1;
    } finally {
        await sequelize.close();
    }
}

main().catch(() => {
    console.error('Database schema check failed. Verify the selected connection and model configuration.');
    process.exitCode = 1;
});
