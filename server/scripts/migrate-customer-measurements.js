'use strict';

// Explicit schema change for saved customer measurements. Server startup never calls this.
async function main() {
    require('dotenv').config();
    const sequelize = require('../src/config/database');
    try {
        require('../src/models');
        // Creates the table only when it is missing; existing tables are not altered.
        await sequelize.models.CustomerMeasurement.sync();
        await sequelize.query(`
            CREATE TABLE IF NOT EXISTS schema_migrations (
                id VARCHAR(64) NOT NULL PRIMARY KEY,
                applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                note VARCHAR(255) NOT NULL
            ) ENGINE=InnoDB
        `);
        await sequelize.query(`
            INSERT IGNORE INTO schema_migrations (id, note)
            VALUES ('004_customer_measurements', 'Added saved customer measurements.')
        `);
        console.log('Customer measurement migration applied.');
    } finally {
        await sequelize.close();
    }
}

main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
});
