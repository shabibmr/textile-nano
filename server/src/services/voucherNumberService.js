/**
 * Voucher Number Service
 * Handles sequential voucher number generation
 */

const { VoucherConfig } = require('../models');

class VoucherNumberService {
    /**
     * Generate next voucher number for a voucher type
     * @param {Number} voucherTypeId - Voucher type configuration ID
     * @param {Number} fiscalYearId - Fiscal year ID
     * @param {Number} branchId - Branch ID
     * @returns {String} - Generated voucher number
     */
    async generateVoucherNumber(voucherTypeId, fiscalYearId, branchId) {
        // Find voucher configuration
        const config = await VoucherConfig.findOne({
            where: {
                id: voucherTypeId,
                fiscalYearId,
                branchId
            }
        });

        if (!config) {
            throw new Error(`Voucher configuration not found for type ${voucherTypeId}`);
        }

        // Get next number
        const nextNumber = await this.getNextNumber(config);

        // Format voucher number based on configuration
        const voucherNumber = this.formatVoucherNumber(config, nextNumber);

        // Update last number in config
        await config.update({
            lastNumber: nextNumber
        });

        return voucherNumber;
    }

    /**
     * Get next sequential number
     * @param {Object} config - Voucher configuration
     * @returns {Number} - Next number in sequence
     */
    async getNextNumber(config) {
        const { lastNumber = 0, startingNumber = 1 } = config;

        if (lastNumber === 0) {
            return startingNumber;
        }

        return lastNumber + 1;
    }

    /**
     * Format voucher number based on configuration
     * @param {Object} config - Voucher configuration with prefix, suffix, padding
     * @param {Number} number - Sequential number
     * @returns {String} - Formatted voucher number
     */
    formatVoucherNumber(config, number) {
        const {
            prefix = '',
            suffix = '',
            numberPadding = 4,
            separator = '-'
        } = config;

        // Pad number with zeros
        const paddedNumber = String(number).padStart(numberPadding, '0');

        // Build voucher number
        const parts = [];
        if (prefix) parts.push(prefix);
        parts.push(paddedNumber);
        if (suffix) parts.push(suffix);

        return parts.join(separator);
    }

    /**
     * Validate voucher number format
     * @param {String} voucherNumber - Voucher number to validate
     * @param {Object} config - Voucher configuration
     * @returns {Boolean} - True if valid format
     */
    validateVoucherNumber(voucherNumber, config) {
        const { prefix = '', suffix = '', separator = '-' } = config;

        // Build regex pattern
        const pattern = new RegExp(
            `^${prefix}${separator}\\d+${suffix ? separator + suffix : ''}$`
        );

        return pattern.test(voucherNumber);
    }

    /**
     * Check if voucher number exists
     * @param {String} Model - Sequelize model
     * @param {String} voucherNumber - Voucher number to check
     * @returns {Boolean} - True if exists
     */
    async voucherNumberExists(Model, voucherNumber) {
        const existing = await Model.findOne({
            where: { voucherNo: voucherNumber }
        });

        return !!existing;
    }
}

module.exports = new VoucherNumberService();
