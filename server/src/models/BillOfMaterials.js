const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const BillOfMaterials = sequelize.define('BillOfMaterials', {
    bomId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'bom_id'
    },
    finishedItemId: {
        type: DataTypes.INTEGER,
        field: 'finished_item_id'
    },
    rawItemId: {
        type: DataTypes.INTEGER,
        field: 'raw_item_id'
    },
    quantity: {
        type: DataTypes.DECIMAL(15, 4)
    },
    uomId: {
        type: DataTypes.INTEGER,
        field: 'uom_id'
    }
}, {
    tableName: 'bill_of_materials',
    timestamps: false
});

module.exports = BillOfMaterials;
