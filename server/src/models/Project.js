const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');

const Project = sequelize.define('Project', {
    projectId: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: true,
        field: 'project_id'
    },
    projectName: {
        type: DataTypes.STRING(100),
        allowNull: false,
        field: 'project_name'
    },
    startDate: {
        type: DataTypes.DATEONLY,
        field: 'start_date'
    },
    endDate: {
        type: DataTypes.DATEONLY,
        field: 'end_date'
    },
    status: {
        type: DataTypes.STRING(20),
        defaultValue: 'Active',
        validate: {
            isIn: [['Active', 'Completed', 'OnHold']]
        }
    },
    description: {
        type: DataTypes.TEXT
    }
}, {
    tableName: 'projects',
    timestamps: false
});

module.exports = Project;
