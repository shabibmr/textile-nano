'use strict';

const bcrypt = require('bcryptjs');

async function request(base, method, path, { token, body } = {}) {
    const response = await fetch(base + path, {
        method,
        headers: {
            'content-type': 'application/json',
            ...(token ? { authorization: `Bearer ${token}` } : {})
        },
        body: body === undefined ? undefined : JSON.stringify(body)
    });
    const text = await response.text();
    let data = null;
    if (text) {
        try { data = JSON.parse(text); } catch { data = text; }
    }
    if (!response.ok) {
        const message = data && data.error ? data.error : text;
        throw new Error(`${method} ${path} -> ${response.status}: ${message}`);
    }
    return data;
}

async function main() {
    require('dotenv').config();
    if (process.env.DB_HOST !== '127.0.0.1' || process.env.DB_NAME !== 'algo_tailor_dev') {
        throw new Error('Refusing to run outside the local algo_tailor_dev database.');
    }
    if (!process.env.JWT_SECRET || !process.env.JWT_SECRET.trim()) {
        throw new Error('JWT_SECRET is empty.');
    }

    const { app } = require('../src');
    const sequelize = require('../src/config/database');
    const { recordSchemaBaseline, checkDatabase } = require('../src/services/databaseLifecycle');
    const { inspectSchema } = require('../src/services/schemaCompatibility');
    require('../src/models');

    await checkDatabase(sequelize);
    await recordSchemaBaseline(sequelize);
    const report = await inspectSchema(sequelize);
    if (!report.compatible) {
        throw new Error(`Schema is not compatible: ${JSON.stringify(report.missingTables)} ${JSON.stringify(report.missingColumns)}`);
    }

    const server = await new Promise((resolve) => {
        const listening = app.listen(0, '127.0.0.1', () => resolve(listening));
    });
    const { port } = server.address();
    const base = `http://127.0.0.1:${port}`;
    const created = {};

    try {
        const email = process.env.ADMIN_EMAIL || 'admin@localhost';
        const password = process.env.ADMIN_PASSWORD;
        if (!password || password.length < 8) {
            throw new Error('ADMIN_PASSWORD must be at least 8 characters.');
        }

        let session;
        const [users] = await sequelize.query('SELECT COUNT(*) AS c FROM users');
        if (Number(users[0].c) === 0) {
            session = await request(base, 'POST', '/api/auth/register', {
                body: { email, password, fullName: 'Local Admin' }
            });
        } else {
            session = await request(base, 'POST', '/api/auth/login', {
                body: { email, password }
            });
        }
        const token = session.token;
        const me = await request(base, 'GET', '/api/auth/me', { token });
        if (String(me.id) !== String(session.user.id)) {
            throw new Error('Authenticated user does not match /auth/me.');
        }

        const companies = await request(base, 'GET', '/api/companies', { token });
        let company = companies.find((row) => row.company_name === 'Algo Tailor Dev');
        if (!company) {
            company = await request(base, 'POST', '/api/companies', {
                token,
                body: { company_name: 'Algo Tailor Dev', base_currency: 'INR', is_active: true }
            });
        }
        const loaded = await request(base, 'GET', `/api/companies/${company.company_id}`, { token });
        if (loaded.company_name !== 'Algo Tailor Dev') {
            throw new Error('Company readback failed.');
        }

        const branches = await request(base, 'GET', '/api/branches', { token });
        let branch = branches.find((row) => row.branch_code === 'MAIN');
        if (!branch) {
            branch = await request(base, 'POST', '/api/branches', {
                token,
                body: {
                    company_id: company.company_id,
                    branch_name: 'Main',
                    branch_code: 'MAIN',
                    is_active: true
                }
            });
        }

        const uom = await request(base, 'POST', '/api/uoms', {
            token,
            body: { uom_name: 'Piece verify', uom_symbol: 'pcv', decimal_points: 0 }
        });
        created.uomId = uom.uom_id;
        const godown = await request(base, 'POST', '/api/godowns', {
            token,
            body: { godown_name: 'Verify godown' }
        });
        created.godownId = godown.godown_id;
        const item = await request(base, 'POST', '/api/items', {
            token,
            body: { item_name: 'Verify fabric', item_code: `VF${Date.now()}` }
        });
        created.itemId = item.itemId || item.item_id;
        const debit = await request(base, 'POST', '/api/ledgers', {
            token,
            body: { ledger_name: `Verify customer ${Date.now()}`, ledger_type: 'Customer' }
        });
        const credit = await request(base, 'POST', '/api/ledgers', {
            token,
            body: { ledger_name: `Verify sales ${Date.now()}` }
        });
        created.ledgerIds = [debit.ledgerId || debit.ledger_id, credit.ledgerId || credit.ledger_id];

        const voucher = await request(base, 'POST', '/api/transactions/sales-vouchers', {
            token,
            body: {
                voucherNo: `SV${Date.now()}`,
                voucherDate: '2026-12-24',
                branchId: branch.branch_id,
                fiscalYear: '2026-27',
                totalAmount: 100,
                subTotal: 100,
                lineItems: [{
                    itemId: created.itemId,
                    uomId: created.uomId,
                    quantity: 2,
                    rate: 50,
                    grossAmount: 100,
                    netAmount: 100,
                    godownId: created.godownId
                }],
                lineLedgers: [
                    { ledgerId: created.ledgerIds[0], debitAmount: 100, creditAmount: 0 },
                    { ledgerId: created.ledgerIds[1], debitAmount: 0, creditAmount: 100 }
                ]
            }
        });
        created.voucherId = voucher.id;

        const [stock] = await sequelize.query(
            'SELECT qty_in, qty_out FROM stock_ledger WHERE item_id = :id',
            { replacements: { id: created.itemId } }
        );
        const [ledgers] = await sequelize.query(
            'SELECT debit_amount, credit_amount FROM transaction_ledgers WHERE transaction_id = :id AND transaction_type = :type',
            { replacements: { id: voucher.id, type: 'SALES_VOUCHER' } }
        );
        if (stock.length !== 1 || Number(stock[0].qty_out) !== 2) {
            throw new Error(`Stock posting mismatch: ${JSON.stringify(stock)}`);
        }
        const debitTotal = ledgers.reduce((sum, row) => sum + Number(row.debit_amount), 0);
        const creditTotal = ledgers.reduce((sum, row) => sum + Number(row.credit_amount), 0);
        if (ledgers.length !== 2 || debitTotal !== 100 || creditTotal !== 100) {
            throw new Error(`Accounting posting mismatch: ${JSON.stringify(ledgers)}`);
        }

        const passwordOk = await bcrypt.compare(
            password,
            (await sequelize.query('SELECT password_hash FROM users WHERE user_id = :id', {
                replacements: { id: me.userId }
            }))[0][0].password_hash
        );
        if (!passwordOk) throw new Error('Stored password hash does not match.');

        console.log(JSON.stringify({
            schema: {
                expectedTableCount: report.expectedTableCount,
                existingTableCount: report.existingTableCount,
                compatible: report.compatible
            },
            userId: me.userId,
            companyId: company.company_id,
            branchId: branch.branch_id,
            salesVoucherId: voucher.id,
            stockQtyOut: Number(stock[0].qty_out),
            ledgerLines: ledgers.length
        }, null, 2));
    } finally {
        if (created.voucherId) {
            await sequelize.query('DELETE FROM transaction_ledgers WHERE transaction_id = :id', { replacements: { id: created.voucherId } });
            await sequelize.query('DELETE FROM stock_ledger WHERE item_id = :id', { replacements: { id: created.itemId } });
            await sequelize.query('DELETE FROM sales_voucher_line_ledgers WHERE main_id = :id', { replacements: { id: created.voucherId } });
            await sequelize.query('DELETE FROM sales_voucher_line_items WHERE main_id = :id', { replacements: { id: created.voucherId } });
            await sequelize.query('DELETE FROM sales_voucher_main WHERE id = :id', { replacements: { id: created.voucherId } });
        }
        if (created.ledgerIds) {
            await sequelize.query('DELETE FROM ledgers WHERE ledger_id IN (:ids)', { replacements: { ids: created.ledgerIds } });
        }
        if (created.itemId) await sequelize.query('DELETE FROM items WHERE item_id = :id', { replacements: { id: created.itemId } });
        if (created.godownId) await sequelize.query('DELETE FROM godowns WHERE godown_id = :id', { replacements: { id: created.godownId } });
        if (created.uomId) await sequelize.query('DELETE FROM uom WHERE uom_id = :id', { replacements: { id: created.uomId } });
        await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
        await sequelize.close();
    }
}

main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
});
