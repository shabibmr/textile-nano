const { DataTypes } = require('sequelize');
const sequelize = require('../../config/database');

const StockIssueRequestLineItems = sequelize.define('StockIssueRequestLineItems', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    mainId: { type: DataTypes.INTEGER, allowNull: false, field: 'main_id' },
    itemId: { type: DataTypes.INTEGER, allowNull: false, field: 'item_id' },
    description: { type: DataTypes.TEXT },
    uomId: { type: DataTypes.INTEGER, allowNull: false, field: 'uom_id' },
    quantity: { type: DataTypes.DECIMAL(15, 4), allowNull: false },
    godownId: { type: DataTypes.INTEGER, field: 'godown_id' },
    batchNo: { type: DataTypes.STRING(50), field: 'batch_no' }
}, { tableName: 'STOCK_ISSUE_REQUEST_Line_Items', timestamps: false });

module.exports = StockIssueRequestLineItems;
