/**
 * Stock Service
 * Handles all stock-related calculations and updates
 */

const { StockLedger, Item, Godown } = require('../models');
const { STOCK_MOVEMENT_TYPES, getStockEffect } = require('../constants');

function plainQty(value) {
    const number = Number(value || 0);
    return Math.round(number * 1000) / 1000;
}

function lineItemId(line) {
    const id = Number(line.itemId);
    return Number.isFinite(id) ? id : null;
}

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
        const ledger = Number(row.qtyIn || 0) - Number(row.qtyOut || 0);
        // Opening quantity lives on the item, so a sale can use it.
        const item = await Item.findByPk(itemId, { attributes: ['openingBalanceQuantity'] });
        return ledger + Number(item?.openingBalanceQuantity || 0);
    }

    /**
     * On-hand quantity for each item: opening quantity plus the stock ledger.
     */
    async onHandFor(items) {
        const ids = [...new Set(items.map((item) => item.itemId).filter((id) => id != null))];
        const ledger = new Map();
        if (ids.length > 0) {
            const rows = await StockLedger.findAll({
                attributes: [
                    'itemId',
                    [StockLedger.sequelize.fn('SUM', StockLedger.sequelize.col('qty_in')), 'qtyIn'],
                    [StockLedger.sequelize.fn('SUM', StockLedger.sequelize.col('qty_out')), 'qtyOut']
                ],
                where: { itemId: ids },
                group: ['itemId'],
                raw: true
            });
            for (const row of rows) {
                const id = Number(row.itemId ?? row.item_id);
                ledger.set(id, Number(row.qtyIn || 0) - Number(row.qtyOut || 0));
            }
        }
        return items.map((item) => {
            const opening = Number(item.openingBalanceQuantity || 0);
            return plainQty(opening + (ledger.get(Number(item.itemId)) || 0));
        });
    }

    /**
     * Quantities a sale edit needs on top of what that invoice already took.
     */
    extraToIssue(previousLines, nextLines) {
        const issued = new Map();
        for (const line of previousLines || []) {
            const itemId = lineItemId(line);
            if (itemId == null) continue;
            issued.set(itemId, (issued.get(itemId) || 0) + Number(line.quantity || 0));
        }
        const wanted = new Map();
        const godownOf = new Map();
        for (const line of nextLines || []) {
            const itemId = lineItemId(line);
            if (itemId == null) continue;
            wanted.set(itemId, (wanted.get(itemId) || 0) + Number(line.quantity || 0));
            if (line.godownId) godownOf.set(itemId, line.godownId);
        }
        const extra = [];
        for (const [itemId, quantity] of wanted) {
            const more = quantity - (issued.get(itemId) || 0);
            if (more > 0) extra.push({ itemId, godownId: godownOf.get(itemId), quantity: more });
        }
        return extra;
    }

    refusalMessage(validation) {
        const first = validation.errors[0];
        if (!first) return 'Not enough stock.';
        return `Not enough stock. ${first.itemName}: ${first.availableQuantity} available, ${first.requiredQuantity} required`;
    }

    /**
     * Validate stock availability before issuing
     * @param {Array} items - Array of items to validate
     * @returns {Object} - { valid: boolean, errors: [] }
     */
    async validateStockAvailability(items) {
        const errors = [];
        const required = new Map();
        for (const item of items) {
            const itemId = lineItemId(item);
            const quantity = Number(item.quantity);
            if (itemId == null || !quantity) continue;
            const current = required.get(itemId) || { itemId, godownId: item.godownId, quantity: 0 };
            current.quantity += quantity;
            if (item.godownId) current.godownId = item.godownId;
            required.set(itemId, current);
        }

        for (const item of required.values()) {
            const { itemId, godownId, quantity } = item;
            const itemDetails = await Item.findByPk(itemId);
            if (itemDetails && itemDetails.isStockMonitored === false) continue;

            const currentStock = await this.getStockBalance(itemId, godownId);

            if (currentStock < quantity) {
                const godownDetails = godownId ? await Godown.findByPk(godownId) : null;

                errors.push({
                    itemId,
                    itemName: itemDetails?.itemName || 'Unknown',
                    godownId,
                    godownName: godownDetails?.godownName || 'Unknown',
                    requiredQuantity: plainQty(quantity),
                    availableQuantity: plainQty(currentStock),
                    shortfall: plainQty(quantity - currentStock)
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
