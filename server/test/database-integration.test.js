'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { once } = require('node:events');

// Never connect from a normal unit-test run. CI provisions an empty,
// disposable database and explicitly enables this suite.
const enabled = process.env.RUN_DATABASE_INTEGRATION === 'true';

test('database readiness and company/branch persistence against the initialized schema', { skip: !enabled }, async () => {
    const { requireDisposableSchema } = require('../src/services/databaseLifecycle');
    requireDisposableSchema(process.env);
    const models = require('../src/models');
    const { sequelize, Company, Branch } = models;
    let server;
    let company;
    let branch;
    try {
        const { app } = require('../src/index');
        server = app.listen(0, '127.0.0.1');
        await once(server, 'listening');
        const base = 'http://127.0.0.1:' + server.address().port;
        const readiness = await fetch(base + '/health/ready');
        assert.equal(readiness.status, 200);
        assert.deepEqual(await readiness.json(), { status: 'ready', database: 'available' });

        // Verify relational persistence independently of the incomplete auth API.
        company = await Company.create({ companyName: 'Integration Test Company' });
        assert.ok(company.companyId);
        branch = await Branch.create({
            companyId: company.companyId,
            branchName: 'Integration Test Branch',
            branchCode: 'INT-DB-TEST'
        });
        const persisted = await Branch.findByPk(branch.branchId, {
            include: [{ model: Company, as: 'company' }]
        });
        assert.equal(persisted.companyId, company.companyId);
        assert.equal(persisted.company.companyName, 'Integration Test Company');
        await branch.update({ branchName: 'Updated Test Branch' });
        const updated = await Branch.findByPk(branch.branchId);
        assert.equal(updated.branchName, 'Updated Test Branch');
    } finally {
        try {
            if (branch) await branch.destroy();
            if (company) await company.destroy();
        } finally {
            if (server) await new Promise((resolve, reject) => server.close(error => error ? reject(error) : resolve()));
            await sequelize.close();
        }
    }
});
