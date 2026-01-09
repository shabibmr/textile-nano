const fs = require('fs');
const path = require('path');

// Transaction definitions
const transactions = {
    // Purchase Cycle (remaining models)
    purchase: [
        {
            name: 'PurchaseOrder',
            tables: ['Main', 'LineItems', 'LineLedgers'],
            dbPrefix: 'PURCHASE_ORDER',
            hasSubtotals: true
        },
        {
            name: 'PurchaseVoucher',
            tables: ['Main', 'LineItems', 'LineLedgers'],
            dbPrefix: 'PURCHASE_VOUCHER',
            hasSubtotals: true
        },
        {
            name: 'ReceiptNote',
            tables: ['Main', 'LineItems', 'LineLedgers'],
            dbPrefix: 'RECEIPT_NOTE',
            hasSubtotals: false
        },
        {
            name: 'DebitNote',
            tables: ['Main', 'LineItems', 'LineLedgers'],
            dbPrefix: 'DEBIT_NOTE',
            hasSubtotals: true
        }
    ],
    // Financial Vouchers
    financial: [
        {
            name: 'PaymentVoucher',
            tables: ['Main', 'LineLedgers'],
            dbPrefix: 'PAYMENT_VOUCHER',
            hasSubtotals: false,
            noLineItems: true
        },
        {
            name: 'ReceiptVoucher',
            tables: ['Main', 'LineLedgers'],
            dbPrefix: 'RECEIPT_VOUCHER',
            hasSubtotals: false,
            noLineItems: true
        },
        {
            name: 'JournalRegister',
            tables: ['Main', 'LineLedgers'],
            dbPrefix: 'JOURNAL_REGISTER',
            hasSubtotals: false,
            noLineItems: true,
            noContact: true
        },
        {
            name: 'ContraVoucher',
            tables: ['Main', 'LineLedgers'],
            dbPrefix: 'CONTRA_VOUCHER',
            hasSubtotals: false,
            noLineItems: true,
            noContact: true,
            noLedger: true
        }
    ],
    // Stock Management
    stock: [
        {
            name: 'CurrentStockEntry',
            tables: ['Main', 'LineItems'],
            dbPrefix: 'CURRENT_STOCK_ENTRY',
            hasSubtotals: false,
            noLedgers: true
        },
        {
            name: 'StockJournal',
            tables: ['Main', 'LineItems'],
            dbPrefix: 'STOCK_JOURNAL',
            hasSubtotals: false,
            noLedgers: true
        },
        {
            name: 'GodownTransfer',
            tables: ['Main', 'LineItems'],
            dbPrefix: 'GODOWN_TRANSFER',
            hasSubtotals: false,
            noLedgers: true,
            specialFields: { fromGodownId: true, toGodownId: true }
        },
        {
            name: 'WastageEntries',
            tables: ['Main', 'LineItems'],
            dbPrefix: 'WASTAGE_ENTRIES',
            hasSubtotals: false,
            noLedgers: true
        },
        {
            name: 'StockIssueRequest',
            tables: ['Main', 'LineItems'],
            dbPrefix: 'STOCK_ISSUE_REQUEST',
            hasSubtotals: false,
            noLedgers: true,
            lineItemsNoRateAmount: true
        }
    ],
    // Production & Others
    production: [
        {
            name: 'WorkOrder',
            tables: ['Main', 'LineItems'],
            dbPrefix: 'WORK_ORDER',
            hasSubtotals: false,
            noLedgers: true
        },
        {
            name: 'Quotations',
            tables: ['Main', 'LineItems', 'LineLedgers'],
            dbPrefix: 'QUOTATIONS',
            hasSubtotals: true
        },
        {
            name: 'Proforma',
            tables: ['Main', 'LineItems', 'LineLedgers'],
            dbPrefix: 'PROFORMA',
            hasSubtotals: true
        }
    ]
};

// Template for Main table
const generateMainModel = (transaction) => {
    const { name, dbPrefix, hasSubtotals, noContact, noLedger, specialFields } = transaction;

    let fields = `    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    voucherNo: { type: DataTypes.STRING(50), allowNull: false, field: 'voucher_no' },
    voucherDate: { type: DataTypes.DATEONLY, allowNull: false, field: 'voucher_date' },
    referenceNo: { type: DataTypes.STRING(50), field: 'reference_no' },
    narration: { type: DataTypes.TEXT },
    createdBy: { type: DataTypes.INTEGER, allowNull: false, field: 'created_by' },
    createdOn: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW, field: 'created_on' },
    modifiedBy: { type: DataTypes.INTEGER, field: 'modified_by' },
    modifiedOn: { type: DataTypes.DATE, field: 'modified_on' },
    branchId: { type: DataTypes.INTEGER, allowNull: false, field: 'branch_id' },
    fiscalYear: { type: DataTypes.STRING(20), allowNull: false, field: 'fiscal_year' },
    status: { type: DataTypes.STRING(20), allowNull: false, defaultValue: 'Draft' },
    isCancelled: { type: DataTypes.BOOLEAN, allowNull: false, defaultValue: false, field: 'is_cancelled' },`;

    if (!noLedger) {
        fields += `\n    ledgerId: { type: DataTypes.INTEGER, field: 'ledger_id' },`;
    }

    if (!noContact) {
        fields += `\n    contactId: { type: DataTypes.INTEGER, field: 'contact_id' },`;
    }

    fields += `\n    currencyId: { type: DataTypes.INTEGER, field: 'currency_id' },
    exchangeRate: { type: DataTypes.DECIMAL(10, 4), defaultValue: 1.0000, field: 'exchange_rate' },
    totalAmount: { type: DataTypes.DECIMAL(15, 2), allowNull: false, field: 'total_amount' },`;

    if (hasSubtotals) {
        fields += `
    subTotal: { type: DataTypes.DECIMAL(15, 2), field: 'sub_total' },
    taxTotal: { type: DataTypes.DECIMAL(15, 2), field: 'tax_total' },
    discountTotal: { type: DataTypes.DECIMAL(15, 2), field: 'discount_total' },
    roundOff: { type: DataTypes.DECIMAL(10, 2), field: 'round_off' },`;
    }

    if (specialFields?.fromGodownId) {
        fields += `
    fromGodownId: { type: DataTypes.INTEGER, allowNull: false, field: 'from_godown_id' },
    toGodownId: { type: DataTypes.INTEGER, allowNull: false, field: 'to_godown_id' }`;
    } else {
        fields += `
    godownId: { type: DataTypes.INTEGER, field: 'godown_id' }`;
    }

    return `const { DataTypes } = require('sequelize');
const sequelize = require('../../config/database');

const ${name}Main = sequelize.define('${name}Main', {
${fields}
}, {
    tableName: '${dbPrefix}_Main',
    timestamps: false
});

module.exports = ${name}Main;
`;
};

// Template for LineItems table
const generateLineItemsModel = (transaction) => {
    const { name, dbPrefix, lineItemsNoRateAmount } = transaction;

    let fields = `    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    mainId: { type: DataTypes.INTEGER, allowNull: false, field: 'main_id' },
    itemId: { type: DataTypes.INTEGER, allowNull: false, field: 'item_id' },
    description: { type: DataTypes.TEXT },
    uomId: { type: DataTypes.INTEGER, allowNull: false, field: 'uom_id' },
    quantity: { type: DataTypes.DECIMAL(15, 4), allowNull: false },`;

    if (!lineItemsNoRateAmount) {
        fields += `
    rate: { type: DataTypes.DECIMAL(15, 2), allowNull: false },
    grossAmount: { type: DataTypes.DECIMAL(15, 2), allowNull: false, field: 'gross_amount' },
    discountPercent: { type: DataTypes.DECIMAL(5, 2), field: 'discount_percent' },
    discountAmount: { type: DataTypes.DECIMAL(15, 2), field: 'discount_amount' },
    taxId: { type: DataTypes.INTEGER, field: 'tax_id' },
    taxPercent: { type: DataTypes.DECIMAL(5, 2), field: 'tax_percent' },
    taxAmount: { type: DataTypes.DECIMAL(15, 2), field: 'tax_amount' },
    netAmount: { type: DataTypes.DECIMAL(15, 2), allowNull: false, field: 'net_amount' },`;
    }

    fields += `
    godownId: { type: DataTypes.INTEGER, field: 'godown_id' },
    batchNo: { type: DataTypes.STRING(50), field: 'batch_no' }`;

    return `const { DataTypes } = require('sequelize');
const sequelize = require('../../config/database');

const ${name}LineItems = sequelize.define('${name}LineItems', {
${fields}
}, {
    tableName: '${dbPrefix}_Line_Items',
    timestamps: false
});

module.exports = ${name}LineItems;
`;
};

// Template for LineLedgers table
const generateLineLedgersModel = (transaction) => {
    const { name, dbPrefix } = transaction;

    return `const { DataTypes } = require('sequelize');
const sequelize = require('../../config/database');

const ${name}LineLedgers = sequelize.define('${name}LineLedgers', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    mainId: { type: DataTypes.INTEGER, allowNull: false, field: 'main_id' },
    ledgerId: { type: DataTypes.INTEGER, allowNull: false, field: 'ledger_id' },
    debitAmount: { type: DataTypes.DECIMAL(15, 2), defaultValue: 0, field: 'debit_amount' },
    creditAmount: { type: DataTypes.DECIMAL(15, 2), defaultValue: 0, field: 'credit_amount' },
    narration: { type: DataTypes.TEXT }
}, {
    tableName: '${dbPrefix}_Line_Ledgers',
    timestamps: false
});

module.exports = ${name}LineLedgers;
`;
};

// Main generation function
const generateAllModels = () => {
    const modelsDir = path.join(__dirname, 'transactions');

    // Create transactions directory if it doesn't exist
    if (!fs.existsSync(modelsDir)) {
        fs.mkdirSync(modelsDir, { recursive: true });
    }

    let generatedCount = 0;
    let skippedCount = 0;

    // Process all transaction categories
    Object.entries(transactions).forEach(([category, txList]) => {
        console.log(`\n📦 Processing ${category} transactions...`);

        txList.forEach(transaction => {
            const { name, tables } = transaction;

            // Generate Main model
            if (tables.includes('Main')) {
                const mainPath = path.join(modelsDir, `${name}Main.js`);
                if (!fs.existsSync(mainPath)) {
                    fs.writeFileSync(mainPath, generateMainModel(transaction));
                    console.log(`  ✓ Created ${name}Main.js`);
                    generatedCount++;
                } else {
                    console.log(`  ⊙ Skipped ${name}Main.js (already exists)`);
                    skippedCount++;
                }
            }

            // Generate LineItems model
            if (tables.includes('LineItems')) {
                const lineItemsPath = path.join(modelsDir, `${name}LineItems.js`);
                if (!fs.existsSync(lineItemsPath)) {
                    fs.writeFileSync(lineItemsPath, generateLineItemsModel(transaction));
                    console.log(`  ✓ Created ${name}LineItems.js`);
                    generatedCount++;
                } else {
                    console.log(`  ⊙ Skipped ${name}LineItems.js (already exists)`);
                    skippedCount++;
                }
            }

            // Generate LineLedgers model
            if (tables.includes('LineLedgers')) {
                const lineLedgersPath = path.join(modelsDir, `${name}LineLedgers.js`);
                if (!fs.existsSync(lineLedgersPath)) {
                    fs.writeFileSync(lineLedgersPath, generateLineLedgersModel(transaction));
                    console.log(`  ✓ Created ${name}LineLedgers.js`);
                    generatedCount++;
                } else {
                    console.log(`  ⊙ Skipped ${name}LineLedgers.js (already exists)`);
                    skippedCount++;
                }
            }
        });
    });

    console.log(`\n✅ Generation complete!`);
    console.log(`   📝 Generated: ${generatedCount} files`);
    console.log(`   ⊙ Skipped: ${skippedCount} files (already exist)`);
    console.log(`   📁 Output directory: ${modelsDir}\n`);
};

// Run the generator
if (require.main === module) {
    console.log('🚀 Transaction Model Generator');
    console.log('================================\n');
    generateAllModels();
}

module.exports = { generateAllModels };
