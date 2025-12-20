const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Contact = sequelize.define('Contact', {
    contactId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'contact_id'
    },
    contactName: {
        type: DataTypes.STRING(150),
        field: 'contact_name'
    },
    contactType: {
        type: DataTypes.STRING(20),
        defaultValue: 'Customer',
        validate: {
            isIn: [['Customer', 'Vendor', 'Both']]
        },
        field: 'contact_type'
    },
    email: {
        type: DataTypes.STRING(100)
    },
    phone: {
        type: DataTypes.STRING(20)
    },
    gstin: {
        type: DataTypes.STRING(20)
    },
    creditLimit: {
        type: DataTypes.DECIMAL(15, 2),
        field: 'credit_limit'
    },
    priceListId: {
        type: DataTypes.INTEGER,
        field: 'price_list_id'
    }
}, {
    tableName: 'contacts',
    createdAt: 'created_at',
    updatedAt: false
});

module.exports = Contact;
