'use strict';

// Explicit schema change for the shop's Kandoora field settings, custom
// styles, and stitching prices. Server startup never calls this.
async function main() {
    require('dotenv').config();
    const sequelize = require('../src/config/database');
    try {
        require('../src/models');
        await sequelize.models.CustomerMeasurement.sync();
        await sequelize.models.KandooraSetting.sync();
        const queryInterface = sequelize.getQueryInterface();
        const measurements = await queryInterface.describeTable('customer_measurements');
        if (!measurements.catalogue_version) {
            const { DataTypes } = require('sequelize');
            await queryInterface.addColumn('customer_measurements', 'catalogue_version', {
                type: DataTypes.INTEGER,
                allowNull: true
            });
        }
        await sequelize.query(`
            CREATE TABLE IF NOT EXISTS schema_migrations (
                id VARCHAR(64) NOT NULL PRIMARY KEY,
                applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
                note VARCHAR(255) NOT NULL
            ) ENGINE=InnoDB
        `);
        await sequelize.query(`
            INSERT IGNORE INTO schema_migrations (id, note)
            VALUES ('005_kandoora_settings', 'Added Kandoora field settings, custom styles, and stitching prices.')
        `);
        console.log('Kandoora settings migration applied.');
    } finally {
        await sequelize.close();
    }
}

main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
});
