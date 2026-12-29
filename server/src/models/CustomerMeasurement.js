const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

// One saved, never edited, set of a customer's measurements. The JSON columns
// are stored as text so MySQL and MariaDB return them the same way.
const CustomerMeasurement = sequelize.define('CustomerMeasurement', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true
    },
    revisionUid: {
        type: DataTypes.STRING(36),
        allowNull: false,
        unique: true,
        field: 'revision_uid'
    },
    contactId: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'contact_id'
    },
    templateId: {
        type: DataTypes.STRING(50),
        allowNull: false,
        field: 'template_id'
    },
    templateVersion: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'template_version'
    },
    catalogueVersion: {
        type: DataTypes.INTEGER,
        allowNull: true,
        field: 'catalogue_version'
    },
    fieldValues: {
        type: DataTypes.TEXT,
        allowNull: false,
        field: 'field_values'
    },
    style: {
        type: DataTypes.TEXT,
        allowNull: false
    },
    stitching: {
        type: DataTypes.TEXT,
        allowNull: false
    },
    notes: {
        type: DataTypes.TEXT,
        allowNull: false
    },
    createdBy: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'created_by'
    },
    createdOn: {
        type: DataTypes.DATE,
        allowNull: false,
        defaultValue: DataTypes.NOW,
        field: 'created_on'
    }
}, {
    tableName: 'customer_measurements',
    timestamps: false
});

module.exports = CustomerMeasurement;
