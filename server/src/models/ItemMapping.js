const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const ItemMapping = sequelize.define('ItemMapping', {
    mappingId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'mapping_id'
    },
    sourceItemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'source_item_id'
    },
    targetItemId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'target_item_id'
    },
    conversionFactor: {
        type: DataTypes.DECIMAL(15, 6),
        allowNull: false,
        defaultValue: 1,
        field: 'conversion_factor',
        comment: '1 source item = conversionFactor * target item'
    },
    mappingType: {
        type: DataTypes.STRING(50),
        field: 'mapping_type',
        comment: 'Alternative/Substitute/Equivalent/Component'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        allowNull: false,
        defaultValue: true,
        field: 'is_active'
    },
    effectiveFrom: {
        type: DataTypes.DATEONLY,
        field: 'effective_from'
    },
    effectiveTo: {
        type: DataTypes.DATEONLY,
        field: 'effective_to'
    },
    notes: {
        type: DataTypes.TEXT
    }
}, {
    tableName: 'item_mapping',
    timestamps: false,
    indexes: [
        {
            fields: ['source_item_id']
        },
        {
            fields: ['target_item_id']
        }
    ]
});

module.exports = ItemMapping;
