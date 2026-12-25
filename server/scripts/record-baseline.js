'use strict';

async function main() {
    const sequelize = require('../src/config/database');
    try {
        const { recordSchemaBaseline } = require('../src/services/databaseLifecycle');
        await recordSchemaBaseline(sequelize);
        const [rows] = await sequelize.query(
            'SELECT id, note FROM schema_migrations ORDER BY id'
        );
        console.log(JSON.stringify(rows, null, 2));
    } finally {
        await sequelize.close();
    }
}

main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
});
