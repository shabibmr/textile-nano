'use strict';

// Explicit schema change for tailor work orders. Server startup never calls this.
async function main() {
    require('dotenv').config();
    const sequelize = require('../src/config/database');
    const queryInterface = sequelize.getQueryInterface();
    const { DataTypes } = require('sequelize');
    try {
        const tables = new Set((await queryInterface.showAllTables()).map((name) => String(name).toLowerCase()));
        if (!tables.has('measurement_points')) {
            await queryInterface.createTable('measurement_points', {
                point_id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
                item_id: { type: DataTypes.INTEGER, allowNull: false },
                point_name: { type: DataTypes.STRING(100), allowNull: false }
            });
        }
        if (!tables.has('branch_voucher_configs')) {
            await queryInterface.createTable('branch_voucher_configs', {
                id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
                branch_id: { type: DataTypes.INTEGER, allowNull: false },
                voucher_name: { type: DataTypes.STRING(50), allowNull: false },
                prefix: { type: DataTypes.STRING(10), allowNull: false, defaultValue: 'TWO' },
                last_number: { type: DataTypes.INTEGER, allowNull: false, defaultValue: 0 },
                number_padding: { type: DataTypes.INTEGER, allowNull: false, defaultValue: 4 }
            });
        }
        if (!tables.has('tailor_work_order_measurements')) {
            await queryInterface.createTable('tailor_work_order_measurements', {
                id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
                order_id: { type: DataTypes.INTEGER, allowNull: false },
                point_id: { type: DataTypes.INTEGER, allowNull: false },
                measured_length: { type: DataTypes.DECIMAL(15, 2), allowNull: false }
            });
        }
        if (!tables.has('tailor_work_order_materials')) {
            await queryInterface.createTable('tailor_work_order_materials', {
                id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
                order_id: { type: DataTypes.INTEGER, allowNull: false },
                item_id: { type: DataTypes.INTEGER, allowNull: false },
                uom_id: { type: DataTypes.INTEGER, allowNull: false },
                quantity: { type: DataTypes.DECIMAL(15, 4), allowNull: false }
            });
        }
        if (!tables.has('tailor_work_order_receipts')) {
            await queryInterface.createTable('tailor_work_order_receipts', {
                id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
                order_id: { type: DataTypes.INTEGER, allowNull: false },
                receipt_voucher_id: { type: DataTypes.INTEGER, allowNull: false }
            });
        }
        if (!tables.has('tailor_work_order_payments')) {
            await queryInterface.createTable('tailor_work_order_payments', {
                id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
                order_id: { type: DataTypes.INTEGER, allowNull: false },
                payment_voucher_id: { type: DataTypes.INTEGER, allowNull: false }
            });
        }
        if (!tables.has('tailor_work_orders')) {
            await queryInterface.createTable('tailor_work_orders', {
                id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
                voucher_no: { type: DataTypes.STRING(50), allowNull: false, unique: true },
                branch_id: { type: DataTypes.INTEGER, allowNull: false },
                fiscal_year: { type: DataTypes.STRING(20), allowNull: false },
                customer_contact_id: { type: DataTypes.INTEGER, allowNull: false },
                customer_ledger_id: { type: DataTypes.INTEGER, allowNull: false },
                tailor_contact_id: { type: DataTypes.INTEGER, allowNull: false },
                tailor_ledger_id: { type: DataTypes.INTEGER, allowNull: false },
                customer_price: { type: DataTypes.DECIMAL(15, 2), allowNull: false },
                stitching_rate: { type: DataTypes.DECIMAL(15, 2), allowNull: false },
                expected_delivery: { type: DataTypes.DATEONLY, allowNull: false },
                finished_item_id: { type: DataTypes.INTEGER, allowNull: false },
                status: { type: DataTypes.STRING(20), allowNull: false, defaultValue: 'Draft' },
                is_cancelled: { type: DataTypes.BOOLEAN, allowNull: false, defaultValue: false },
                sales_voucher_id: { type: DataTypes.INTEGER },
                purchase_voucher_id: { type: DataTypes.INTEGER },
                created_by: { type: DataTypes.INTEGER, allowNull: false },
                created_on: { type: DataTypes.DATE, allowNull: false }
            });
        }
        try {
            await sequelize.query(
                'CREATE UNIQUE INDEX sku_properties_prop_name ON sku_properties (prop_name)'
            );
        } catch (error) {
            const errno = error.original?.errno ?? error.parent?.errno;
            const message = `${error.message || ''} ${error.original?.sqlMessage || ''} ${error.parent?.sqlMessage || ''}`;
            const indexAlreadyExists = errno === 1061 || /duplicate key name|already exists/i.test(message);
            if (!indexAlreadyExists) throw error;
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
            VALUES (
                '002_tailor_work_orders',
                'Added measurement points, branch voucher configs, and tailor work orders.'
            )
        `);
        await sequelize.query(`
            INSERT IGNORE INTO schema_migrations (id, note)
            VALUES (
                '003_tailor_work_order_lines',
                'Added tailor measurements, raw materials, receipt links, and payment links.'
            )
        `);
        console.log('Tailor work order migration applied.');
    } finally {
        await sequelize.close();
    }
}

main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
});
