/**
 * Stock Service
 * Handles all stock-related calculations and updates
 */

const { StockLedger, Item, Godown } = require('../models');
const { STOCK_MOVEMENT_TYPES, getStockEffect } = require('../constants');

class StockService {
    /**
     * Update stock levels for items
     * @param {Array} items - Array of items with itemId, godownId, quantity
     * @param {String} movementType - Type of stock movement (IN/OUT/TRANSFER/etc)
     * @param {Object} options - Additional options (transaction, voucherType, voucherId, etc)
     */
    async updateStock(items, movementType, options = {}) {
        const { transaction, voucherDate } = options;
        const stockEffect = getStockEffect(movementType);

        if (stockEffect === 0) {
            // No stock impact for this movement type
            return;
        }

        for (const item of items) {
            const { itemId, godownId, quantity, rate = 0 } = item;

            if (!itemId || !quantity) continue;

            const qty = Number(quantity);
            // stock_ledger.voucher_id references the vouchers table, not a
            // sales or purchase voucher id. Leave it empty unless that parent exists.
            await StockLedger.create({
                itemId,
                godownId,
                voucherId: options.ledgerVoucherId || null,
                transactionDate: voucherDate || new Date(),
                qtyIn: stockEffect > 0 ? qty : 0,
                qtyOut: stockEffect < 0 ? qty : 0,
                rate
            }, { transaction });
        }
    }

    /**
     * Get current stock balance for an item in a godown
     * @param {Number} itemId - Item ID
     * @param {Number} godownId - Godown ID (optional, if null returns total stock)
     */
    async getStockBalance(itemId, godownId = null) {
        const where = { itemId };
        if (godownId) where.godownId = godownId;

        const stockEntries = await StockLedger.findAll({
            where,
            attributes: [
                [StockLedger.sequelize.fn('SUM', StockLedger.sequelize.col('qty_in')), 'qtyIn'],
                [StockLedger.sequelize.fn('SUM', StockLedger.sequelize.col('qty_out')), 'qtyOut']
            ]
        });
        const row = stockEntries[0]?.dataValues || {};
        return Number(row.qtyIn || 0) - Number(row.qtyOut || 0);
    }

    /**
     * Validate stock availability before issuing
     * @param {Array} items - Array of items to validate
     * @returns {Object} - { valid: boolean, errors: [] }
     */
    async validateStockAvailability(items) {
        const errors = [];

        for (const item of items) {
            const { itemId, godownId, quantity } = item;

            if (!itemId || !quantity) continue;

            const currentStock = await this.getStockBalance(itemId, godownId);

            if (currentStock < quantity) {
                const itemDetails = await Item.findByPk(itemId);
                const godownDetails = godownId ? await Godown.findByPk(godownId) : null;

                errors.push({
                    itemId,
                    itemName: itemDetails?.name || 'Unknown',
                    godownId,
                    godownName: godownDetails?.name || 'Unknown',
                    requiredQuantity: quantity,
                    availableQuantity: currentStock,
                    shortfall: quantity - currentStock
                });
            }
        }

        return {
            valid: errors.length === 0,
            errors
        };
    }

    /**
     * Create or update batch for an item
     * @param {Number} itemId - Item ID
     * @param {Number} godownId - Godown ID
     * @param {Object} batchData - Batch details (batchNo, mfgDate, expDate, etc)
     */
    async createBatch(itemId, godownId, batchData) {
        // TODO: Implement batch tracking
        // This would create entries in BatchesMain table
        throw new Error('Batch tracking not yet implemented');
    }
}

module.exports = new StockService();
