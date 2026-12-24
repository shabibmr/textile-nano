const express = require('express');
const router = express.Router();

// Import all transaction routes
const salesOrderRoutes = require('./transactions/salesOrderRoutes');
const salesVoucherRoutes = require('./transactions/salesVoucherRoutes');
const deliveryNoteRoutes = require('./transactions/deliveryNoteRoutes');
const creditNoteRoutes = require('./transactions/creditNoteRoutes');
const purchaseOrderRoutes = require('./transactions/purchaseOrderRoutes');
const purchaseVoucherRoutes = require('./transactions/purchaseVoucherRoutes');
const receiptNoteRoutes = require('./transactions/receiptNoteRoutes');
const debitNoteRoutes = require('./transactions/debitNoteRoutes');
const paymentVoucherRoutes = require('./transactions/paymentVoucherRoutes');
const receiptVoucherRoutes = require('./transactions/receiptVoucherRoutes');
const journalRegisterRoutes = require('./transactions/journalRegisterRoutes');
const contraVoucherRoutes = require('./transactions/contraVoucherRoutes');
const currentStockEntryRoutes = require('./transactions/currentStockEntryRoutes');
const godownTransferRoutes = require('./transactions/godownTransferRoutes');
const stockJournalRoutes = require('./transactions/stockJournalRoutes');
const wastageEntriesRoutes = require('./transactions/wastageEntriesRoutes');
const stockIssueRequestRoutes = require('./transactions/stockIssueRequestRoutes');
const workOrderRoutes = require('./transactions/workOrderRoutes');
const tailorWorkOrderRoutes = require('./transactions/tailorWorkOrderRoutes');
const quotationsRoutes = require('./transactions/quotationsRoutes');
const proformaRoutes = require('./transactions/proformaRoutes');

// Sales Cycle
router.use('/sales-orders', salesOrderRoutes);
router.use('/sales-vouchers', salesVoucherRoutes);
router.use('/delivery-notes', deliveryNoteRoutes);
router.use('/credit-notes', creditNoteRoutes);

// Purchase Cycle  
router.use('/purchase-orders', purchaseOrderRoutes);
router.use('/purchase-vouchers', purchaseVoucherRoutes);
router.use('/receipt-notes', receiptNoteRoutes);
router.use('/debit-notes', debitNoteRoutes);

// Financial Vouchers
router.use('/payment-vouchers', paymentVoucherRoutes);
router.use('/receipt-vouchers', receiptVoucherRoutes);
router.use('/journal-vouchers', journalRegisterRoutes);
router.use('/contra-vouchers', contraVoucherRoutes);

// Stock Management
router.use('/current-stock', currentStockEntryRoutes);
router.use('/godown-transfers', godownTransferRoutes);
router.use('/stock-journals', stockJournalRoutes);
router.use('/wastage-entries', wastageEntriesRoutes);
router.use('/stock-issue-requests', stockIssueRequestRoutes);

// Production & Others
router.use('/work-orders', workOrderRoutes);
router.use('/tailor-work-orders', tailorWorkOrderRoutes);
router.use('/quotations', quotationsRoutes);
router.use('/proformas', proformaRoutes);

module.exports = router;
