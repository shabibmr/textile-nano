'use strict';

const { AccountGroup, Ledger } = require('../models');

const PARTIES = {
    Customer: { ledgerType: 'Customer', groupName: 'Sundry Debtors', nature: 'Assets' },
    Vendor: { ledgerType: 'Vendor', groupName: 'Sundry Creditors', nature: 'Liabilities' }
};

// Gives a contact the ledger its bills post to, unless it already has one.
// A contact of type Both is filed as a customer.
async function ensurePartyLedger(contact, transaction) {
    const where = { contactId: contact.contactId };
    if (await Ledger.count({ where, transaction })) return false;
    const party = PARTIES[contact.contactType] || PARTIES.Customer;
    const [group] = await AccountGroup.findOrCreate({
        where: { groupName: party.groupName },
        defaults: { nature: party.nature },
        transaction
    });
    const name = String(contact.contactName || '').trim() || 'Contact';
    const taken = await Ledger.count({ where: { ledgerName: name }, transaction });
    await Ledger.create({
        ...where,
        ledgerName: taken ? `${name.slice(0, 135)} (${contact.contactId})` : name,
        ledgerType: party.ledgerType,
        groupId: group.groupId,
        billwiseRecords: true
    }, { transaction });
    return true;
}

module.exports = { ensurePartyLedger };
