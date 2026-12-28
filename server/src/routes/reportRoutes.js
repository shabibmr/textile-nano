'use strict';

const express = require('express');
const { show } = require('../controllers/reportController');

const router = express.Router();
const names = [
    'tailor-work-orders',
    'delivery-due',
    'customer-amount-due',
    'tailor-amount-due',
    'finished-item-sales',
    'raw-material-issued',
    'stock',
    'ledger-statement',
    'cash-book',
    'bank-book',
    'day-book',
    'bill-wise-outstanding'
];

for (const name of names) {
    router.get(`/${name}`, show(name));
}

module.exports = router;
