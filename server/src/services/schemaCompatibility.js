'use strict';

function registeredSchema(sequelize) {
    const tables = new Map();
    for (const model of Object.values(sequelize.models)) {
        const name = model.getTableName();
        const table = typeof name === 'string' ? name : name.tableName;
        const columns = tables.get(table) || new Set();
        for (const [attribute, definition] of Object.entries(model.rawAttributes)) {
            if (definition.type?.key === 'VIRTUAL') continue;
            columns.add(definition.field || attribute);
        }
        tables.set(table, columns);
    }
    if (tables.size === 0) throw new Error('No models are registered.');
    return tables;
}

// Read-only inspection: no CREATE/ALTER/DROP, no modification of customer data.
// Checks names/presence, not types, precision, indexes, or referential constraints.
async function inspectSchema(sequelize) {
    const expected = registeredSchema(sequelize);
    await sequelize.authenticate();
    const queryInterface = sequelize.getQueryInterface();
    const actualNames = await queryInterface.showAllTables();
    const actualByLower = new Map(actualNames.map((name) => [String(name).toLowerCase(), name]));
    const missingTables = [];
    const missingColumns = [];
    for (const [table, columns] of expected) {
        // MySQL on this host stores the canonical mixed-case voucher names in lowercase.
        const actualTable = actualByLower.get(String(table).toLowerCase());
        if (!actualTable) {
            missingTables.push(table);
            continue;
        }
        const description = await queryInterface.describeTable(actualTable);
        for (const column of columns) {
            if (!Object.prototype.hasOwnProperty.call(description, column)) {
                missingColumns.push({ table, column });
            }
        }
    }
    return {
        expectedTableCount: expected.size,
        existingTableCount: actualNames.length,
        missingTables,
        missingColumns,
        compatible: missingTables.length === 0 && missingColumns.length === 0
    };
}

module.exports = { registeredSchema, inspectSchema };
