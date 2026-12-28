'use strict';

// Creates the missing party ledger for contacts saved before contacts got one.
// Safe to run again.
require('dotenv').config({ quiet: true });
const { sequelize, Contact } = require('../src/models');
const { ensurePartyLedger } = require('../src/services/partyLedger');

async function main() {
    let added = 0;
    await sequelize.transaction(async (transaction) => {
        for (const contact of await Contact.findAll({ order: [['contactId', 'ASC']], transaction })) {
            if (await ensurePartyLedger(contact, transaction)) added += 1;
        }
    });
    console.log(`Added ${added} party ledger(s).`);
}

main()
    .catch((error) => {
        console.error(error.message);
        process.exitCode = 1;
    })
    .finally(() => sequelize.close());
