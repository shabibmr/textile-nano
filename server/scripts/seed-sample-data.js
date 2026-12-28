'use strict';

// Adds starter and sample data for a textile / tailoring shop.
// Safe to run again: rows are matched by name and existing rows are never changed.
require('dotenv').config({ quiet: true });
const sequelize = require('../src/config/database');
const m = require('../src/models');
const { UNIQUE_VOUCHER_TYPES } = require('../src/constants');

const added = {};

async function main() {
    await sequelize.transaction(async (transaction) => {
        async function ensure(Model, where, defaults = {}) {
            const [row, created] = await Model.findOrCreate({ where, defaults, transaction });
            if (created) added[Model.name] = (added[Model.name] || 0) + 1;
            return row;
        }

        // Organisation
        let company = await m.Company.findOne({ order: [['companyId', 'ASC']], transaction });
        company ||= await ensure(m.Company, { companyName: 'Sample Textiles' },
            { legalName: 'Sample Textiles', baseCurrency: 'INR', fiscalYearStart: '2026-04-01' });
        let branch = await m.Branch.findOne({ where: { companyId: company.companyId }, order: [['branchId', 'ASC']], transaction });
        branch ||= await ensure(m.Branch, { branchCode: 'MAIN' }, { companyId: company.companyId, branchName: 'Main Branch' });

        if (!await m.FiscalYear.findOne({ where: { isActive: true }, transaction })) {
            await ensure(m.FiscalYear, { yearName: '2026-27' }, { startDate: '2026-04-01', endDate: '2027-03-31', isActive: true });
        }

        // Voucher numbering
        await ensure(m.BranchVoucherConfig, { branchId: branch.branchId, voucherName: 'Tailor Work Order' },
            { prefix: 'TWO', lastNumber: 0, numberPadding: 4 });
        const title = (type) => type.split('_').map((w) => w[0] + w.slice(1).toLowerCase()).join(' ');
        const stockTypes = /SALES_VOUCHER|PURCHASE_VOUCHER|DELIVERY|RECEIPT_NOTE|CREDIT|DEBIT|STOCK|GODOWN|WASTAGE/;
        const moneyTypes = /SALES_VOUCHER|PURCHASE_VOUCHER|CREDIT|DEBIT|PAYMENT|RECEIPT_VOUCHER|JOURNAL_VOUCHER|CONTRA/;
        for (const type of UNIQUE_VOUCHER_TYPES) {
            const code = type.split('_').map((w) => w[0]).join('');
            await ensure(m.VoucherConfig, { voucherName: title(type) }, {
                shortCode: code, numberSeriesPrefix: code,
                isInventoryAffecting: stockTypes.test(type), isAccountingAffecting: moneyTypes.test(type)
            });
        }

        // Units
        const uom = {};
        for (const [name, symbol, decimals] of [
            ['Pieces', 'Pcs', 0], ['Metre', 'm', 2], ['Centimetre', 'cm', 1], ['Inch', 'in', 2], ['Yard', 'yd', 2],
            ['Kilogram', 'kg', 3], ['Gram', 'g', 0], ['Dozen', 'dz', 0], ['Set', 'set', 0], ['Roll', 'roll', 0], ['Box', 'box', 0]
        ]) uom[name] = await ensure(m.Uom, { uomName: name }, { uomSymbol: symbol, decimalPoints: decimals });

        // Inventory groups, categories, brand, taxes, godowns, item properties
        const group = {};
        for (const [name, parent] of [
            ['Clothes'], ['Fabrics'], ['Accessories'], ['Finished Garments', 'Clothes'],
            ['Readymade Garments', 'Clothes'], ['Trims', 'Accessories']
        ]) group[name] = await ensure(m.InventoryGroup, { groupName: name }, { parentGroupId: parent ? group[parent].groupId : null });

        const category = {};
        for (const name of ['Men', 'Women', 'Kids', 'Cotton', 'Silk', 'Linen', 'Synthetic', 'Stitching Material']) {
            category[name] = await ensure(m.ItemCategory, { categoryName: name });
        }
        const brand = await ensure(m.Brand, { brandName: 'Unbranded' });

        const tax = {};
        for (const rate of [0, 12, 18]) {
            tax[rate] = await ensure(m.TaxMaster, { taxName: `GST ${rate}%` }, {
                totalRate: rate, cgstRate: rate / 2, sgstRate: rate / 2, igstRate: rate, effectiveFrom: '2026-04-01'
            });
        }
        // UAE VAT is a single 5% rate, in force since 1 January 2018.
        tax[5] = await ensure(m.TaxMaster, { taxName: 'UAE VAT' }, {
            totalRate: 5, effectiveFrom: '2018-01-01'
        });
        await ensure(m.Godown, { godownName: 'Main Store' }, { locationName: 'Main Branch', default: true });
        await ensure(m.Godown, { godownName: 'Stitching Unit' }, { locationName: 'Main Branch', isProductionUnit: true });
        for (const name of ['Color', 'Size', 'Fabric', 'Pattern']) await ensure(m.SkuProperty, { propName: name });

        // Sample items. Opening stock is left empty.
        async function item(code, name, groupName, categoryName, unit, rate, cost, price, extra = {}) {
            return ensure(m.Item, { itemCode: code }, {
                itemName: name, groupId: group[groupName].groupId, categoryId: category[categoryName].categoryId,
                brandId: brand.brandId, defaultUomId: uom[unit].uomId, taxId: tax[rate].taxId, taxRate: rate,
                stdCost: cost, defaultPrice: price, ...extra
            });
        }
        const stitched = { isProduced: true, isCustomItem: true, isPurchaseItem: false, isStockMonitored: false };
        const raw = { isRawMaterial: true };
        const garments = [
            [await item('FG-SHIRT', 'Stitched Shirt', 'Finished Garments', 'Men', 'Pieces', 5, 350, 650, stitched),
                ['Length', 'Chest', 'Waist', 'Shoulder', 'Sleeve', 'Collar', 'Cuff']],
            [await item('FG-PANT', 'Stitched Trouser', 'Finished Garments', 'Men', 'Pieces', 5, 400, 750, stitched),
                ['Length', 'Waist', 'Hip', 'Thigh', 'Knee', 'Bottom', 'Crotch']],
            [await item('FG-KURTA', 'Stitched Kurta', 'Finished Garments', 'Men', 'Pieces', 5, 400, 800, stitched),
                ['Length', 'Chest', 'Waist', 'Hip', 'Shoulder', 'Sleeve', 'Neck']],
            [await item('FG-BLOUSE', 'Stitched Blouse', 'Finished Garments', 'Women', 'Pieces', 5, 300, 600, stitched),
                ['Length', 'Bust', 'Waist', 'Shoulder', 'Sleeve', 'Armhole', 'Front Neck', 'Back Neck']],
            [await item('FG-CHURIDAR', 'Stitched Churidar Set', 'Finished Garments', 'Women', 'Set', 5, 500, 950, stitched),
                ['Top Length', 'Bust', 'Waist', 'Hip', 'Shoulder', 'Sleeve', 'Bottom Length', 'Ankle']]
        ];
        for (const [row, points] of garments) {
            // Keep a measurement template the user has already edited.
            if (await m.MeasurementPoint.count({ where: { itemId: row.itemId }, transaction })) continue;
            for (const pointName of points) await ensure(m.MeasurementPoint, { itemId: row.itemId, pointName });
        }
        await item('RM-COTTON', 'Cotton Fabric', 'Fabrics', 'Cotton', 'Metre', 5, 180, 260, raw);
        await item('RM-LINEN', 'Linen Fabric', 'Fabrics', 'Linen', 'Metre', 5, 420, 580, raw);
        await item('RM-SILK', 'Silk Fabric', 'Fabrics', 'Silk', 'Metre', 5, 650, 900, raw);
        await item('RM-LINING', 'Lining Cloth', 'Fabrics', 'Synthetic', 'Metre', 5, 60, 90, raw);
        const button = await item('TR-BUTTON', 'Shirt Buttons', 'Trims', 'Stitching Material', 'Pieces', 12, 1, 2, raw);
        await item('TR-ZIP', 'Zip 7 inch', 'Trims', 'Stitching Material', 'Pieces', 12, 6, 12, raw);
        await item('TR-THREAD', 'Stitching Thread', 'Trims', 'Stitching Material', 'Roll', 12, 25, 40, raw);
        await item('RD-TSHIRT', 'Readymade T-Shirt', 'Readymade Garments', 'Men', 'Pieces', 5, 220, 399);
        await ensure(m.UomConversion, { itemId: button.itemId, baseUnit: uom.Dozen.uomId, toUnit: uom.Pieces.uomId }, { conversionFactor: 12 });

        // Chart of accounts
        const account = {};
        for (const [name, nature, parent] of [
            ['Capital Account', 'Equities'], ['Current Assets', 'Assets'], ['Fixed Assets', 'Assets'],
            ['Current Liabilities', 'Liabilities'], ['Loans', 'Liabilities'], ['Sales Accounts', 'Income'],
            ['Indirect Income', 'Income'], ['Purchase Accounts', 'Expense'], ['Direct Expenses', 'Expense'],
            ['Indirect Expenses', 'Expense'], ['Cash-in-Hand', 'Assets', 'Current Assets'],
            ['Bank Accounts', 'Assets', 'Current Assets'], ['Sundry Debtors', 'Assets', 'Current Assets'],
            ['Stock-in-Hand', 'Assets', 'Current Assets'], ['Sundry Creditors', 'Liabilities', 'Current Liabilities'],
            ['Duties and Taxes', 'Liabilities', 'Current Liabilities']
        ]) account[name] = await ensure(m.AccountGroup, { groupName: name }, { nature, parentGroupId: parent ? account[parent].groupId : null });

        async function ledger(name, groupName, extra = {}) {
            return ensure(m.Ledger, { ledgerName: name }, { groupId: account[groupName].groupId, ...extra });
        }
        await ledger('Cash', 'Cash-in-Hand', { isCashAccount: true });
        await ledger('Bank Account', 'Bank Accounts', { isBankAccount: true });
        for (const [name, groupName] of [
            ['Owner Capital', 'Capital Account'], ['Sales', 'Sales Accounts'], ['Stitching Income', 'Sales Accounts'],
            ['Sales Returns', 'Sales Accounts'], ['Discount Received', 'Indirect Income'],
            ['Purchases', 'Purchase Accounts'], ['Purchase Returns', 'Purchase Accounts'],
            ['Stitching Charges', 'Direct Expenses'], ['Freight Inward', 'Direct Expenses'], ['Rent', 'Indirect Expenses'],
            ['Salaries', 'Indirect Expenses'], ['Electricity', 'Indirect Expenses'],
            ['Discount Allowed', 'Indirect Expenses'], ['Round Off', 'Indirect Expenses'],
            ['Miscellaneous Expenses', 'Indirect Expenses'], ['CGST', 'Duties and Taxes'],
            ['SGST', 'Duties and Taxes'], ['IGST', 'Duties and Taxes']
        ]) await ledger(name, groupName);

        // Sample parties, plus a ledger for every contact that has none.
        for (const [contactName, contactType] of [
            ['Walk-in Customer', 'Customer'], ['Sample Customer', 'Customer'],
            ['Sample Tailor', 'Vendor'], ['Sample Fabric Supplier', 'Vendor']
        ]) await ensure(m.Contact, { contactName }, { contactType });

        for (const contact of await m.Contact.findAll({ transaction })) {
            if (await m.Ledger.count({ where: { contactId: contact.contactId }, transaction })) continue;
            const vendor = contact.contactType === 'Vendor';
            const taken = await m.Ledger.count({ where: { ledgerName: contact.contactName }, transaction });
            await ledger(taken ? `${contact.contactName} (${contact.contactId})` : contact.contactName,
                vendor ? 'Sundry Creditors' : 'Sundry Debtors',
                { contactId: contact.contactId, ledgerType: vendor ? 'Vendor' : 'Customer', billwiseRecords: true });
        }

        // HR and users
        for (const deptName of ['Sales', 'Stitching', 'Accounts', 'Store']) await ensure(m.Department, { deptName });
        for (const designationName of ['Manager', 'Salesperson', 'Cutting Master', 'Accountant', 'Store Keeper']) {
            await ensure(m.Designation, { designationName });
        }
        // Role names the app understands.
        for (const groupName of ['admin', 'billing']) await ensure(m.UserGroup, { groupName }, { isActive: true });
        await ensure(m.CostCenter, { centerName: 'Main Shop' }, { code: 'SHOP' });
        await ensure(m.PriceList, { priceListName: 'Retail' }, { currency: 'INR', validFrom: '2026-04-01' });
    });
    console.log(Object.keys(added).length ? added : 'Nothing to add.');
}

main()
    .catch((error) => {
        console.error(error.message, error.parent?.sqlMessage || '');
        process.exitCode = 1;
    })
    .finally(() => sequelize.close());
