/**
 * Accounting Service
 * Handles automatic accounting entry generation and ledger posting
 */

const { TransactionLedgers, BillToBillMapping, Ledger } = require('../models');
const { ACCOUNT_TYPES } = require('../constants');

class AccountingService {
    /**
     * Generate ledger entries for a voucher
     * @param {String} voucherType - Type of voucher
     * @param {Object} data - Voucher data with amount, party, etc
     * @returns {Array} - Array of ledger entry objects
     */
    async generateLedgerEntries(voucherType, data) {
        const entries = [];

        // This is a placeholder for business logic
        // Actual implementation would depend on voucher type and accounting rules

        switch (voucherType) {
            case 'SALES_VOUCHER':
                entries.push(...await this._generateSalesLedgers(data));
                break;
            case 'PURCHASE_VOUCHER':
                entries.push(...await this._generatePurchaseLedgers(data));
                break;
            case 'PAYMENT_VOUCHER':
                entries.push(...await this._generatePaymentLedgers(data));
                break;
            case 'RECEIPT_VOUCHER':
                entries.push(...await this._generateReceiptLedgers(data));
                break;
            default:
                // For other vouchers, use provided ledger entries
                break;
        }

        return entries;
    }

    /**
     * Post ledger entries to TransactionLedgers
     * @param {Number} mainId - Main transaction ID
     * @param {Array} ledgerEntries - Ledger entries to post
     * @param {Object} options - Transaction options
     */
    /**
     * Copy a voucher's own ledger lines into the shared transaction ledger.
     * Lines must already balance. This does not invent sales or tax accounts.
     */
    async postVoucherLedgers(voucher, lineLedgers, transactionType, options = {}) {
        const entries = (lineLedgers || []).filter((entry) => entry.ledgerId).map((entry) => ({
            transactionId: voucher.id,
            transactionType,
            ledgerId: entry.ledgerId,
            debitAmount: Number(entry.debitAmount || 0),
            creditAmount: Number(entry.creditAmount || 0),
            narration: entry.narration || null,
            voucherDate: voucher.voucherDate,
            voucherNo: voucher.voucherNo
        }));
        if (entries.length === 0) return;
        await this.postToLedgers(voucher.id, entries, options);
    }

    async postToLedgers(mainId, ledgerEntries, options = {}) {
        const { transaction } = options;

        if (!ledgerEntries || ledgerEntries.length === 0) {
            return;
        }

        // Validate debit/credit balance
        const validation = this.validateDebitCreditBalance(ledgerEntries);
        if (!validation.valid) {
            throw new Error(`Unbalanced entry: Debit=${validation.totalDebit}, Credit=${validation.totalCredit}`);
        }

        // Post entries
        for (const entry of ledgerEntries) {
            await TransactionLedgers.create({
                ...entry,
                mainId
            }, { transaction });

            // Create bill-to-bill mapping if applicable
            if (entry.billToBillAmount && entry.billToBillAmount > 0) {
                await this.createBillToBillMapping(
                    mainId,
                    entry.ledgerId,
                    entry.billToBillAmount,
                    { transaction }
                );
            }
        }
    }

    /**
     * Validate that debits equal credits
     * @param {Array} entries - Ledger entries
     * @returns {Object} - { valid: boolean, totalDebit, totalCredit }
     */
    validateDebitCreditBalance(entries) {
        const totalDebit = entries.reduce((sum, e) => sum + (e.debitAmount || 0), 0);
        const totalCredit = entries.reduce((sum, e) => sum + (e.creditAmount || 0), 0);

        // Allow for small rounding differences (0.01)
        const difference = Math.abs(totalDebit - totalCredit);

        return {
            valid: difference < 0.01,
            totalDebit,
            totalCredit,
            difference
        };
    }

    /**
     * Create bill-to-bill mapping for outstanding tracking
     * @param {Number} voucherId - Voucher ID
     * @param {Number} ledgerId - Ledger ID
     * @param {Number} amount - Amount
     * @param {Object} options - Transaction options
     */
    async createBillToBillMapping(voucherId, ledgerId, amount, options = {}) {
        const { transaction } = options;

        await BillToBillMapping.create({
            voucherId,
            ledgerId,
            billAmount: amount,
            paidAmount: 0,
            balanceAmount: amount,
            isSettled: false
        }, { transaction });
    }

    /**
     * Generate sales ledger entries
     * @private
     */
    async _generateSalesLedgers(data) {
        const { customerId, totalAmount, taxAmount = 0, discountAmount = 0 } = data;
        const entries = [];

        // Debit: Customer (receivable)
        entries.push({
            ledgerId: customerId,
            debitAmount: totalAmount,
            creditAmount: 0,
            description: 'Sales to customer'
        });

        // Credit: Sales account (needs to be configured per company)
        // This is simplified - actual implementation would lookup sales account
        const netAmount = totalAmount - taxAmount;
        entries.push({
            ledgerId: null, // TODO: Get sales ledger from config
            debitAmount: 0,
            creditAmount: netAmount,
            description: 'Sales revenue'
        });

        // Credit: Tax account (if applicable)
        if (taxAmount > 0) {
            entries.push({
                ledgerId: null, // TODO: Get tax ledger from config
                debitAmount: 0,
                creditAmount: taxAmount,
                description: 'Sales tax'
            });
        }

        return entries;
    }

    /**
     * Generate purchase ledger entries
     * @private
     */
    async _generatePurchaseLedgers(data) {
        const { vendorId, totalAmount, taxAmount = 0 } = data;
        const entries = [];

        // Credit: Vendor (payable)
        entries.push({
            ledgerId: vendorId,
            debitAmount: 0,
            creditAmount: totalAmount,
            description: 'Purchase from vendor'
        });

        // Debit: Purchase account
        const netAmount = totalAmount - taxAmount;
        entries.push({
            ledgerId: null, // TODO: Get purchase ledger from config
            debitAmount: netAmount,
            creditAmount: 0,
            description: 'Purchase expense'
        });

        // Debit: Tax input
        if (taxAmount > 0) {
            entries.push({
                ledgerId: null, // TODO: Get tax input ledger from config
                debitAmount: taxAmount,
                creditAmount: 0,
                description: 'Input tax'
            });
        }

        return entries;
    }

    /**
     * Generate payment ledger entries
     * @private
     */
    async _generatePaymentLedgers(data) {
        const { ledgerId, amount, bankAccountId } = data;

        return [
            // Debit: Expense/Payable account
            {
                ledgerId,
                debitAmount: amount,
                creditAmount: 0,
                description: 'Payment made'
            },
            // Credit: Cash/Bank account
            {
                ledgerId: bankAccountId,
                debitAmount: 0,
                creditAmount: amount,
                description: 'Payment from bank'
            }
        ];
    }

    /**
     * Generate receipt ledger entries
     * @private
     */
    async _generateReceiptLedgers(data) {
        const { ledgerId, amount, bankAccountId } = data;

        return [
            // Debit: Cash/Bank account
            {
                ledgerId: bankAccountId,
                debitAmount: amount,
                creditAmount: 0,
                description: 'Receipt to bank'
            },
            // Credit: Income/Receivable account
            {
                ledgerId,
                debitAmount: 0,
                creditAmount: amount,
                description: 'Receipt received'
            }
        ];
    }
}

module.exports = new AccountingService();
