const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const User = sequelize.define('User', {
    userId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'user_id'
    },
    userGroupId: {
        type: DataTypes.INTEGER,
        field: 'user_group_id'
    },
    username: {
        type: DataTypes.STRING(100),
        allowNull: false,
        unique: true
    },
    passwordHash: {
        type: DataTypes.STRING(255),
        allowNull: false,
        field: 'password_hash'
    },
    email: {
        type: DataTypes.STRING(150)
    },
    primaryPhone: {
        type: DataTypes.STRING(20),
        field: 'primary_phone'
    },
    fullName: {
        type: DataTypes.STRING(150),
        field: 'full_name'
    },
    biometricId: {
        type: DataTypes.STRING(100),
        field: 'biometric_id'
    },
    isActive: {
        type: DataTypes.BOOLEAN,
        defaultValue: true,
        field: 'is_active'
    }
}, {
    tableName: 'users',
    defaultScope: { attributes: { exclude: ['passwordHash'] } },
    scopes: { withPassword: {} },
    createdAt: 'created_at',
    updatedAt: false
});

// Never serialize a password hash, including when explicitly selected for authentication.
User.prototype.toJSON = function () {
    const values = { ...this.get({ plain: true }) };
    delete values.passwordHash;
    return values;
};

module.exports = User;
