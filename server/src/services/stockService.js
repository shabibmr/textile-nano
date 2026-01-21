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
        const { transaction, voucherType, voucherId, voucherDate } = options;
        const stockEffect = getStockEffect(movementType);

        if (stockEffect === 0) {
            // No stock impact for this movement type
            return;
        }

        for (const item of items) {
            const { itemId, godownId, quantity, rate = 0, uomId } = item;

            if (!itemId || !quantity) continue;

            // Create stock ledger entry
            await StockLedger.create({
                itemId,
                godownId,
                voucherType,
                voucherId,
                voucherDate: voucherDate || new Date(),
                quantity: quantity * stockEffect, // Positive for IN, negative for OUT
                rate,
                movementType,
                uomId
            }, { transaction });

            // TODO: Update current stock balance in a separate StockBalance table
            // This would maintain running balances for quick querying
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
                [StockLedger.sequelize.fn('SUM', StockLedger.sequelize.col('quantity')), 'totalQuantity']
            ]
        });

        return stockEntries[0]?.dataValues?.totalQuantity || 0;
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

    /**
     * Reverse stock movement (when voucher is cancelled/updated)
     * @param {String} voucherType - Voucher type
     * @param {Number} voucherId - Voucher ID
     */
    async reverseStockMovement(voucherType, voucherId, options = {}) {
        const { transaction } = options;

        // Find all stock ledger entries for this voucher
        const stockEntries = await StockLedger.findAll({
            where: { voucherType, voucherId }
        });

        // Create reverse entries
        for (const entry of stockEntries) {
            await StockLedger.create({
                itemId: entry.itemId,
                godownId: entry.godownId,
                voucherType: entry.voucherType,
                voucherId: entry.voucherId,
                voucherDate: new Date(),
                quantity: -entry.quantity, // Reverse the quantity
                rate: entry.rate,
                movementType: entry.movementType,
                uomId: entry.uomId,
                remarks: `Reversal of ${entry.id}`
            }, { transaction });
        }
    }
}

module.exports = new StockService();
