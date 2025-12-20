const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Address = sequelize.define('Address', {
    addressId: {
        type: DataTypes.BIGINT,
        primaryKey: true,
        autoIncrement: true,
        field: 'address_id'
    },
    entityType: {
        type: DataTypes.STRING(20),
        allowNull: false,
        validate: {
            isIn: [['Company', 'User', 'Contact', 'Godown']]
        },
        field: 'entity_type'
    },
    entityId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'entity_id'
    },
    addressLine1: {
        type: DataTypes.STRING(255),
        field: 'address_line_1'
    },
    addressLine2: {
        type: DataTypes.STRING(255),
        field: 'address_line_2'
    },
    city: {
        type: DataTypes.STRING(100)
    },
    state: {
        type: DataTypes.STRING(100)
    },
    country: {
        type: DataTypes.STRING(100)
    },
    zipCode: {
        type: DataTypes.STRING(20),
        field: 'zip_code'
    },
    isDefault: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
        field: 'is_default'
    }
}, {
    tableName: 'addresses',
    timestamps: false
});

module.exports = Address;
