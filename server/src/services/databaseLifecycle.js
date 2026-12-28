'use strict';

// Keep runtime connection checks separate from all schema-changing operations.
async function checkDatabase(sequelize) {
    await sequelize.authenticate();
}

function readinessHandler(sequelize) {
    return async (_req, res) => {
        try {
            await checkDatabase(sequelize);
            return res.status(200).json({ status: 'ready', database: 'available' });
        } catch {
            return res.status(503).json({ status: 'not_ready', database: 'unavailable' });
        }
    };
}

function requireDisposableSchema(env) {
    const database = env.DB_NAME || '';
    if (
        !['development', 'test'].includes(env.NODE_ENV) ||
        env.DB_ALLOW_SCHEMA_INIT !== 'true' ||
        !/^[A-Za-z][A-Za-z0-9_]*_(dev|test)$/.test(database)
    ) {
        throw new Error(
            'Schema initialization requires NODE_ENV=development or test, ' +
            'DB_ALLOW_SCHEMA_INIT=true, and an explicit DB_NAME ending in _dev or _test.'
        );
    }
}

async function initializeEmptyDatabase(sequelize, env = process.env) {
    requireDisposableSchema(env);
    if (sequelize.config.database !== env.DB_NAME) {
        throw new Error('Configured database does not match the explicit DB_NAME.');
    }
    await checkDatabase(sequelize);
    const tables = await sequelize.getQueryInterface().showAllTables();
    if (!Array.isArray(tables) || tables.length !== 0) {
        throw new Error('Schema initialization requires an empty database.');
    }
    // Never use alter or force; existing databases need reviewed migrations.
    await sequelize.sync({ alter: false, force: false });
}

// Records that the current database was adopted. It does not alter business tables.
async function recordSchemaBaseline(sequelize) {
    await sequelize.query(`
        CREATE TABLE IF NOT EXISTS schema_migrations (
            id VARCHAR(64) NOT NULL PRIMARY KEY,
            applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
            note VARCHAR(255) NOT NULL
        ) ENGINE=InnoDB
    `);
    await sequelize.query(`
        INSERT IGNORE INTO schema_migrations (id, note)
        VALUES (
            '001_existing_schema',
            'Adopted the existing database tables. No business tables were altered.'
        )
    `);
}

module.exports = {
    checkDatabase,
    readinessHandler,
    requireDisposableSchema,
    initializeEmptyDatabase,
    recordSchemaBaseline
};
