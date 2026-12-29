const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

// One row for the shop's Kandoora measurement fields, custom styles, and
// stitching prices. JSON is stored as text so MySQL and MariaDB match.
const KandooraSetting = sequelize.define('KandooraSetting', {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true
    },
    fieldVersion: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'field_version'
    },
    fields: {
        type: DataTypes.TEXT,
        allowNull: false
    },
    catalogueVersion: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'catalogue_version'
    },
    customOptions: {
        type: DataTypes.TEXT,
        allowNull: false,
        field: 'custom_options'
    },
    stitchingVersion: {
        type: DataTypes.INTEGER,
        allowNull: false,
        field: 'stitching_version'
    },
    stitching: {
        type: DataTypes.TEXT,
        allowNull: false
    }
}, {
    tableName: 'kandoora_settings',
    timestamps: false
});

module.exports = KandooraSetting;
