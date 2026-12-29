// Import all models
const Company = require('./Company');
const Branch = require('./Branch');
const FiscalYear = require('./FiscalYear');
const UserGroup = require('./UserGroup');
const Department = require('./Department');
const Designation = require('./Designation');
const Brand = require('./Brand');
const ItemCategory = require('./ItemCategory');
const TaxMaster = require('./TaxMaster');
const Uom = require('./Uom');
const InventoryGroup = require('./InventoryGroup');
const Godown = require('./Godown');
const Project = require('./Project');
const CostCenter = require('./CostCenter');
const AccountGroup = require('./AccountGroup');
const PriceList = require('./PriceList');
const VoucherConfig = require('./VoucherConfig');

const User = require('./User');
const Employee = require('./Employee');
const EmployeeSalaryDetail = require('./EmployeeSalaryDetail');
const UomConversion = require('./UomConversion');
const Item = require('./Item');
const ItemBatch = require('./ItemBatch');
const SkuProperty = require('./SkuProperty');
const MeasurementPoint = require('./MeasurementPoint');
const CustomerMeasurement = require('./CustomerMeasurement');
const KandooraSetting = require('./KandooraSetting');
const BranchVoucherConfig = require('./BranchVoucherConfig');
const TailorWorkOrder = require('./TailorWorkOrder');
const TailorWorkOrderMeasurement = require('./TailorWorkOrderMeasurement');
const TailorWorkOrderMaterial = require('./TailorWorkOrderMaterial');
const TailorWorkOrderReceipt = require('./TailorWorkOrderReceipt');
const TailorWorkOrderPayment = require('./TailorWorkOrderPayment');
const SkuMaster = require('./SkuMaster');
const SkuMapping = require('./SkuMapping');
const ItemSku = require('./ItemSku');
const BillOfMaterials = require('./BillOfMaterials');
const ProductionRoute = require('./ProductionRoute');
const Contact = require('./Contact');
const Ledger = require('./Ledger');
const Address = require('./Address');
const SalesRoute = require('./SalesRoute');
const PriceListEntry = require('./PriceListEntry');

const Voucher = require('./Voucher');
const VoucherItem = require('./VoucherItem');
const VoucherLedger = require('./VoucherLedger');
const VoucherShippingDetail = require('./VoucherShippingDetail');
const VoucherPaymentDetail = require('./VoucherPaymentDetail');

// Supporting Transaction Tables
const TransactionItems = require('./TransactionItems');
const BatchesMain = require('./BatchesMain');
const TransactionLedgers = require('./TransactionLedgers');
const BillToBillMapping = require('./BillToBillMapping');
const PaymentTransferDetails = require('./PaymentTransferDetails');
const VoucherExportMapping = require('./VoucherExportMapping');
const ItemMapping = require('./ItemMapping');
const ShippingDetails = require('./ShippingDetails');

// Sales Cycle Transactions
const SalesOrderMain = require('./transactions/SalesOrderMain');
const SalesOrderLineItems = require('./transactions/SalesOrderLineItems');
const SalesOrderLineLedgers = require('./transactions/SalesOrderLineLedgers');
const SalesVoucherMain = require('./transactions/SalesVoucherMain');
const SalesVoucherLineItems = require('./transactions/SalesVoucherLineItems');
const SalesVoucherLineLedgers = require('./transactions/SalesVoucherLineLedgers');
const DeliveryNoteMain = require('./transactions/DeliveryNoteMain');
const DeliveryNoteLineItems = require('./transactions/DeliveryNoteLineItems');
const DeliveryNoteLineLedgers = require('./transactions/DeliveryNoteLineLedgers');
const CreditNoteMain = require('./transactions/CreditNoteMain');
const CreditNoteLineItems = require('./transactions/CreditNoteLineItems');
const CreditNoteLineLedgers = require('./transactions/CreditNoteLineLedgers');

// Purchase Cycle Transactions
const PurchaseOrderMain = require('./transactions/PurchaseOrderMain');
const PurchaseOrderLineItems = require('./transactions/PurchaseOrderLineItems');
const PurchaseOrderLineLedgers = require('./transactions/PurchaseOrderLineLedgers');
const PurchaseVoucherMain = require('./transactions/PurchaseVoucherMain');
const PurchaseVoucherLineItems = require('./transactions/PurchaseVoucherLineItems');
const PurchaseVoucherLineLedgers = require('./transactions/PurchaseVoucherLineLedgers');
const ReceiptNoteMain = require('./transactions/ReceiptNoteMain');
const ReceiptNoteLineItems = require('./transactions/ReceiptNoteLineItems');
const ReceiptNoteLineLedgers = require('./transactions/ReceiptNoteLineLedgers');
const DebitNoteMain = require('./transactions/DebitNoteMain');
const DebitNoteLineItems = require('./transactions/DebitNoteLineItems');
const DebitNoteLineLedgers = require('./transactions/DebitNoteLineLedgers');

// Financial Vouchers
const PaymentVoucherMain = require('./transactions/PaymentVoucherMain');
const PaymentVoucherLineLedgers = require('./transactions/PaymentVoucherLineLedgers');
const ReceiptVoucherMain = require('./transactions/ReceiptVoucherMain');
const ReceiptVoucherLineLedgers = require('./transactions/ReceiptVoucherLineLedgers');
const JournalRegisterMain = require('./transactions/JournalRegisterMain');
const JournalRegisterLineLedgers = require('./transactions/JournalRegisterLineLedgers');
const ContraVoucherMain = require('./transactions/ContraVoucherMain');
const ContraVoucherLineLedgers = require('./transactions/ContraVoucherLineLedgers');

// Stock Management Transactions
const CurrentStockEntryMain = require('./transactions/CurrentStockEntryMain');
const CurrentStockEntryLineItems = require('./transactions/CurrentStockEntryLineItems');
const StockJournalMain = require('./transactions/StockJournalMain');
const StockJournalLineItems = require('./transactions/StockJournalLineItems');
const GodownTransferMain = require('./transactions/GodownTransferMain');
const GodownTransferLineItems = require('./transactions/GodownTransferLineItems');
const WastageEntriesMain = require('./transactions/WastageEntriesMain');
const WastageEntriesLineItems = require('./transactions/WastageEntriesLineItems');
const StockIssueRequestMain = require('./transactions/StockIssueRequestMain');
const StockIssueRequestLineItems = require('./transactions/StockIssueRequestLineItems');

// Production & Others
const WorkOrderMain = require('./transactions/WorkOrderMain');
const WorkOrderLineItems = require('./transactions/WorkOrderLineItems');
const QuotationsMain = require('./transactions/QuotationsMain');
const QuotationsLineItems = require('./transactions/QuotationsLineItems');
const QuotationsLineLedgers = require('./transactions/QuotationsLineLedgers');
const ProformaMain = require('./transactions/ProformaMain');
const ProformaLineItems = require('./transactions/ProformaLineItems');
const ProformaLineLedgers = require('./transactions/ProformaLineLedgers');

const Attendance = require('./Attendance');
const Leave = require('./Leave');
const PayrollTransaction = require('./PayrollTransaction');

const StockLedger = require('./StockLedger');
const BillWiseRecord = require('./BillWiseRecord');

// =================================================================
// LEVEL 1: INDEPENDENT MASTER ASSOCIATIONS
// =================================================================

// Branch → Company
Branch.belongsTo(Company, { foreignKey: 'companyId', as: 'company' });
Company.hasMany(Branch, { foreignKey: 'companyId', as: 'branches' });

// Designation self-reference (hierarchy)
Designation.belongsTo(Designation, { foreignKey: 'parentDesignationId', as: 'parentDesignation' });
Designation.hasMany(Designation, { foreignKey: 'parentDesignationId', as: 'childDesignations' });

// ItemCategory self-reference (hierarchy)
ItemCategory.belongsTo(ItemCategory, { foreignKey: 'parentCategoryId', as: 'parentCategory' });
ItemCategory.hasMany(ItemCategory, { foreignKey: 'parentCategoryId', as: 'childCategories' });

// InventoryGroup self-reference (hierarchy)
InventoryGroup.belongsTo(InventoryGroup, { foreignKey: 'parentGroupId', as: 'parentGroup' });
InventoryGroup.hasMany(InventoryGroup, { foreignKey: 'parentGroupId', as: 'childGroups' });

// CostCenter self-reference (hierarchy)
CostCenter.belongsTo(CostCenter, { foreignKey: 'parentCenterId', as: 'parentCenter' });
CostCenter.hasMany(CostCenter, { foreignKey: 'parentCenterId', as: 'childCenters' });

// AccountGroup self-reference (hierarchy)
AccountGroup.belongsTo(AccountGroup, { foreignKey: 'parentGroupId', as: 'parentGroup' });
AccountGroup.hasMany(AccountGroup, { foreignKey: 'parentGroupId', as: 'childGroups' });

// =================================================================
// LEVEL 2: DEPENDENT MASTER ASSOCIATIONS
// =================================================================

// User → UserGroup
User.belongsTo(UserGroup, { foreignKey: 'userGroupId' });
UserGroup.hasMany(User, { foreignKey: 'userGroupId' });

// Employee → User
Employee.belongsTo(User, { foreignKey: 'userId', as: 'user' });
User.hasOne(Employee, { foreignKey: 'userId', as: 'employeeProfile' });

// Employee → Designation
Employee.belongsTo(Designation, { foreignKey: 'designationId' });
Designation.hasMany(Employee, { foreignKey: 'designationId' });

// Employee → Department
Employee.belongsTo(Department, { foreignKey: 'departmentId' });
Department.hasMany(Employee, { foreignKey: 'departmentId' });

// Department → Employee (head)
Department.belongsTo(Employee, { foreignKey: 'headEmployeeId', as: 'head' });

// EmployeeSalaryDetail → Employee
EmployeeSalaryDetail.belongsTo(Employee, { foreignKey: 'employeeId' });
Employee.hasMany(EmployeeSalaryDetail, { foreignKey: 'employeeId', as: 'salaryDetails' });

// UomConversion → Uom (base and to units) and Item
UomConversion.belongsTo(Uom, { foreignKey: 'baseUnit', as: 'baseUom' });
UomConversion.belongsTo(Uom, { foreignKey: 'toUnit', as: 'toUom' });
UomConversion.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
Uom.hasMany(UomConversion, { foreignKey: 'baseUnit', as: 'conversionsFrom' });
Uom.hasMany(UomConversion, { foreignKey: 'toUnit', as: 'conversionsTo' });
Item.hasMany(UomConversion, { foreignKey: 'itemId', as: 'uomConversionRecords' });

// Item → InventoryGroup
Item.belongsTo(InventoryGroup, { foreignKey: 'groupId', as: 'group' });
InventoryGroup.hasMany(Item, { foreignKey: 'groupId' });

// Item → ItemCategory
Item.belongsTo(ItemCategory, { foreignKey: 'categoryId', as: 'category' });
ItemCategory.hasMany(Item, { foreignKey: 'categoryId' });

// Item → Brand
Item.belongsTo(Brand, { foreignKey: 'brandId', as: 'brand' });
Brand.hasMany(Item, { foreignKey: 'brandId' });

// Item → Uom (default UOM)
Item.belongsTo(Uom, { foreignKey: 'defaultUomId', as: 'defaultUom' });
Uom.hasMany(Item, { foreignKey: 'defaultUomId' });

// Item → TaxMaster
Item.belongsTo(TaxMaster, { foreignKey: 'taxId', as: 'tax' });
TaxMaster.hasMany(Item, { foreignKey: 'taxId' });

// Item → Contact (default vendor)
Item.belongsTo(Contact, { foreignKey: 'defaultVendor', as: 'vendor' });

// ItemBatch → Item
ItemBatch.belongsTo(Item, { foreignKey: 'itemId' });
Item.hasMany(ItemBatch, { foreignKey: 'itemId', as: 'batches' });

// SkuProperty (no associations - standalone property definitions)

TailorWorkOrder.hasMany(TailorWorkOrderMeasurement, { foreignKey: 'orderId', as: 'measurements' });
TailorWorkOrderMeasurement.belongsTo(TailorWorkOrder, { foreignKey: 'orderId', as: 'order' });
TailorWorkOrderMeasurement.belongsTo(MeasurementPoint, { foreignKey: 'pointId', as: 'point' });
MeasurementPoint.hasMany(TailorWorkOrderMeasurement, { foreignKey: 'pointId', as: 'orderMeasurements' });
TailorWorkOrder.hasMany(TailorWorkOrderMaterial, { foreignKey: 'orderId', as: 'materials' });
TailorWorkOrderMaterial.belongsTo(TailorWorkOrder, { foreignKey: 'orderId', as: 'order' });
TailorWorkOrder.hasMany(TailorWorkOrderReceipt, { foreignKey: 'orderId', as: 'receiptLinks' });
TailorWorkOrderReceipt.belongsTo(TailorWorkOrder, { foreignKey: 'orderId', as: 'order' });
TailorWorkOrderReceipt.belongsTo(ReceiptVoucherMain, { foreignKey: 'receiptVoucherId', as: 'receipt' });
TailorWorkOrder.hasMany(TailorWorkOrderPayment, { foreignKey: 'orderId', as: 'paymentLinks' });
TailorWorkOrderPayment.belongsTo(TailorWorkOrder, { foreignKey: 'orderId', as: 'order' });
TailorWorkOrderPayment.belongsTo(PaymentVoucherMain, { foreignKey: 'paymentVoucherId', as: 'payment' });

// SkuMapping → SkuMaster and SkuProperty
SkuMapping.belongsTo(SkuMaster, { foreignKey: 'skuId', as: 'sku' });
SkuMapping.belongsTo(SkuProperty, { foreignKey: 'propId', as: 'property' });
SkuMaster.hasMany(SkuMapping, { foreignKey: 'skuId', as: 'mappings' });
SkuProperty.hasMany(SkuMapping, { foreignKey: 'propId', as: 'mappings' });

// ItemSku → Item and SkuMaster
ItemSku.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
ItemSku.belongsTo(SkuMaster, { foreignKey: 'skuId', as: 'sku' });
Item.hasMany(ItemSku, { foreignKey: 'itemId', as: 'skuVariants' });
SkuMaster.hasMany(ItemSku, { foreignKey: 'skuId', as: 'items' });

// BillOfMaterials → Item (finished and raw)
BillOfMaterials.belongsTo(Item, { foreignKey: 'prodItem', as: 'finishedItem' });
BillOfMaterials.belongsTo(Item, { foreignKey: 'rawItem', as: 'rawMaterial' });
Item.hasMany(BillOfMaterials, { foreignKey: 'prodItem', as: 'bomAsFinished' });
Item.hasMany(BillOfMaterials, { foreignKey: 'rawItem', as: 'bomAsRaw' });

// ProductionRoute → Godown
ProductionRoute.belongsTo(Godown, { foreignKey: 'prodUnit', as: 'productionUnit' });
Godown.hasMany(ProductionRoute, { foreignKey: 'prodUnit', as: 'productionRoutes' });

// Contact → PriceList
Contact.belongsTo(PriceList, { foreignKey: 'priceListId' });
PriceList.hasMany(Contact, { foreignKey: 'priceListId' });

// Ledger → AccountGroup
Ledger.belongsTo(AccountGroup, { foreignKey: 'groupId', as: 'group' });
AccountGroup.hasMany(Ledger, { foreignKey: 'groupId' });

// Ledger → Contact (optional)
Ledger.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
Contact.hasMany(Ledger, { foreignKey: 'contactId', as: 'ledgers' });

// PriceListEntry → PriceList
PriceListEntry.belongsTo(PriceList, { foreignKey: 'priceListId' });
PriceList.hasMany(PriceListEntry, { foreignKey: 'priceListId', as: 'entries' });

// PriceListEntry → Item
PriceListEntry.belongsTo(Item, { foreignKey: 'itemId' });
Item.hasMany(PriceListEntry, { foreignKey: 'itemId' });

// SalesRoute → Employee (salesman)
SalesRoute.belongsTo(Employee, { foreignKey: 'salesmanId', as: 'salesman' });
Employee.hasMany(SalesRoute, { foreignKey: 'salesmanId', as: 'routes' });

// =================================================================
// LEVEL 3: TRANSACTION ASSOCIATIONS
// =================================================================

// Voucher → VoucherConfig
Voucher.belongsTo(VoucherConfig, { foreignKey: 'voucherTypeId', as: 'voucherType' });
VoucherConfig.hasMany(Voucher, { foreignKey: 'voucherTypeId' });

// Voucher → FiscalYear
Voucher.belongsTo(FiscalYear, { foreignKey: 'fiscalYearId', as: 'fiscalYear' });
FiscalYear.hasMany(Voucher, { foreignKey: 'fiscalYearId' });

// Voucher → Ledger
Voucher.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
Ledger.hasMany(Voucher, { foreignKey: 'ledgerId' });

// Voucher → Contact
Voucher.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
Contact.hasMany(Voucher, { foreignKey: 'contactId', as: 'vouchers' });

// Voucher → Godown
Voucher.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
Godown.hasMany(Voucher, { foreignKey: 'godownId' });

// Voucher → Project
Voucher.belongsTo(Project, { foreignKey: 'projectId', as: 'project' });
Project.hasMany(Voucher, { foreignKey: 'projectId' });

// Voucher → CostCenter
Voucher.belongsTo(CostCenter, { foreignKey: 'costCenterId', as: 'costCenter' });
CostCenter.hasMany(Voucher, { foreignKey: 'costCenterId' });

// Voucher → User (created by, modified by)
Voucher.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
Voucher.belongsTo(User, { foreignKey: 'modifiedBy', as: 'modifier' });

// VoucherItem → Voucher (CASCADE DELETE)
VoucherItem.belongsTo(Voucher, { foreignKey: 'voucherId' });
Voucher.hasMany(VoucherItem, { foreignKey: 'voucherId', as: 'items', onDelete: 'CASCADE' });

// VoucherItem → Item
VoucherItem.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
Item.hasMany(VoucherItem, { foreignKey: 'itemId' });

// VoucherItem → ItemBatch
VoucherItem.belongsTo(ItemBatch, { foreignKey: 'batchId', as: 'batch' });
ItemBatch.hasMany(VoucherItem, { foreignKey: 'batchId' });

// VoucherItem → Godown
VoucherItem.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });

// VoucherItem → Uom
VoucherItem.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });

// VoucherLedger → Voucher (CASCADE DELETE)
VoucherLedger.belongsTo(Voucher, { foreignKey: 'voucherId' });
Voucher.hasMany(VoucherLedger, { foreignKey: 'voucherId', as: 'ledgerEntries', onDelete: 'CASCADE' });

// VoucherLedger → Ledger
VoucherLedger.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
Ledger.hasMany(VoucherLedger, { foreignKey: 'ledgerId' });

// VoucherShippingDetail → Voucher (CASCADE DELETE)
VoucherShippingDetail.belongsTo(Voucher, { foreignKey: 'voucherId' });
Voucher.hasOne(VoucherShippingDetail, { foreignKey: 'voucherId', as: 'shippingDetail', onDelete: 'CASCADE' });

// VoucherShippingDetail → Employee (packed by, checked by)
VoucherShippingDetail.belongsTo(Employee, { foreignKey: 'packedBy', as: 'packer' });
VoucherShippingDetail.belongsTo(Employee, { foreignKey: 'checkedBy', as: 'checker' });

// VoucherPaymentDetail → Voucher (CASCADE DELETE)
VoucherPaymentDetail.belongsTo(Voucher, { foreignKey: 'voucherId' });
Voucher.hasOne(VoucherPaymentDetail, { foreignKey: 'voucherId', as: 'paymentDetail', onDelete: 'CASCADE' });

// =================================================================
// HR TRANSACTION ASSOCIATIONS
// =================================================================

// Attendance → Employee
Attendance.belongsTo(Employee, { foreignKey: 'employeeId', as: 'employee' });
Employee.hasMany(Attendance, { foreignKey: 'employeeId', as: 'attendanceRecords' });

// Leave → Employee
Leave.belongsTo(Employee, { foreignKey: 'employeeId', as: 'employee' });
Employee.hasMany(Leave, { foreignKey: 'employeeId', as: 'leaves' });

// Leave → Employee (approved by)
Leave.belongsTo(Employee, { foreignKey: 'approvedBy', as: 'approver' });

// PayrollTransaction → Employee
PayrollTransaction.belongsTo(Employee, { foreignKey: 'employeeId', as: 'employee' });
Employee.hasMany(PayrollTransaction, { foreignKey: 'employeeId', as: 'payrollRecords' });

// =================================================================
// STOCK & REPORTING ASSOCIATIONS
// =================================================================

// StockLedger → Voucher
StockLedger.belongsTo(Voucher, { foreignKey: 'voucherId', as: 'voucher' });
Voucher.hasMany(StockLedger, { foreignKey: 'voucherId', as: 'stockEntries' });

// StockLedger → Item
StockLedger.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
Item.hasMany(StockLedger, { foreignKey: 'itemId', as: 'stockLedgerEntries' });

// StockLedger → Godown
StockLedger.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
Godown.hasMany(StockLedger, { foreignKey: 'godownId' });

// StockLedger → ItemBatch
StockLedger.belongsTo(ItemBatch, { foreignKey: 'batchId', as: 'batch' });

// BillWiseRecord → Voucher
BillWiseRecord.belongsTo(Voucher, { foreignKey: 'voucherId', as: 'voucher' });
Voucher.hasMany(BillWiseRecord, { foreignKey: 'voucherId', as: 'billWiseRecords' });

// =================================================================
// NEW TRANSACTION ENTITIES ASSOCIATIONS
// =================================================================

// ============ SUPPORTING TABLES ASSOCIATIONS ============

// TransactionItems → Item, Godown, BatchesMain
TransactionItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
TransactionItems.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
TransactionItems.belongsTo(BatchesMain, { foreignKey: 'batchId', as: 'batch' });
TransactionItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
Item.hasMany(TransactionItems, { foreignKey: 'itemId', as: 'transactionItems' });

// BatchesMain → Item, Godown
BatchesMain.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
BatchesMain.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
Item.hasMany(BatchesMain, { foreignKey: 'itemId', as: 'stockBatches' });

// TransactionLedgers → Ledger
TransactionLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
Ledger.hasMany(TransactionLedgers, { foreignKey: 'ledgerId', as: 'transactionLedgers' });

// BillToBillMapping → Ledger
BillToBillMapping.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
Ledger.hasMany(BillToBillMapping, { foreignKey: 'ledgerId', as: 'billMappings' });

// ItemMapping → Item (source and target)
ItemMapping.belongsTo(Item, { foreignKey: 'sourceItemId', as: 'sourceItem' });
ItemMapping.belongsTo(Item, { foreignKey: 'targetItemId', as: 'targetItem' });
Item.hasMany(ItemMapping, { foreignKey: 'sourceItemId', as: 'mappingsAsSource' });
Item.hasMany(ItemMapping, { foreignKey: 'targetItemId', as: 'mappingsAsTarget' });

// ============ SALES CYCLE ASSOCIATIONS ============

// Sales Order: Main → LineItems, LineLedgers
SalesOrderMain.hasMany(SalesOrderLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
SalesOrderLineItems.belongsTo(SalesOrderMain, { foreignKey: 'mainId', as: 'main' });
SalesOrderMain.hasMany(SalesOrderLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
SalesOrderLineLedgers.belongsTo(SalesOrderMain, { foreignKey: 'mainId', as: 'main' });

// Sales Order: Foreign Keys
SalesOrderMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
SalesOrderMain.belongsTo(User, { foreignKey: 'modifiedBy', as: 'modifier' });
SalesOrderMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
SalesOrderMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
SalesOrderMain.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
SalesOrderMain.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
SalesOrderLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
SalesOrderLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
SalesOrderLineItems.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
SalesOrderLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// Sales Voucher (Invoice): Main → LineItems, LineLedgers
SalesVoucherMain.hasMany(SalesVoucherLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
SalesVoucherLineItems.belongsTo(SalesVoucherMain, { foreignKey: 'mainId', as: 'main' });
SalesVoucherMain.hasMany(SalesVoucherLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
SalesVoucherLineLedgers.belongsTo(SalesVoucherMain, { foreignKey: 'mainId', as: 'main' });
SalesVoucherMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
SalesVoucherMain.belongsTo(User, { foreignKey: 'modifiedBy', as: 'modifier' });
SalesVoucherMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
SalesVoucherMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
SalesVoucherMain.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
SalesVoucherMain.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
SalesVoucherLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
SalesVoucherLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
SalesVoucherLineItems.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
SalesVoucherLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// Delivery Note: Main → LineItems, LineLedgers
DeliveryNoteMain.hasMany(DeliveryNoteLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
DeliveryNoteLineItems.belongsTo(DeliveryNoteMain, { foreignKey: 'mainId', as: 'main' });
DeliveryNoteMain.hasMany(DeliveryNoteLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
DeliveryNoteLineLedgers.belongsTo(DeliveryNoteMain, { foreignKey: 'mainId', as: 'main' });
DeliveryNoteMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
DeliveryNoteMain.belongsTo(User, { foreignKey: 'modifiedBy', as: 'modifier' });
DeliveryNoteMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
DeliveryNoteMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
DeliveryNoteMain.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
DeliveryNoteMain.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
DeliveryNoteLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
DeliveryNoteLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
DeliveryNoteLineItems.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
DeliveryNoteLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// Credit Note: Main → LineItems, LineLedgers
CreditNoteMain.hasMany(CreditNoteLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
CreditNoteLineItems.belongsTo(CreditNoteMain, { foreignKey: 'mainId', as: 'main' });
CreditNoteMain.hasMany(CreditNoteLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
CreditNoteLineLedgers.belongsTo(CreditNoteMain, { foreignKey: 'mainId', as: 'main' });
CreditNoteMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
CreditNoteMain.belongsTo(User, { foreignKey: 'modifiedBy', as: 'modifier' });
CreditNoteMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
CreditNoteMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
CreditNoteMain.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
CreditNoteLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
CreditNoteLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
CreditNoteLineItems.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
CreditNoteLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// ============ PURCHASE CYCLE ASSOCIATIONS ============

// Purchase Order: Main → LineItems, LineLedgers
PurchaseOrderMain.hasMany(PurchaseOrderLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
PurchaseOrderLineItems.belongsTo(PurchaseOrderMain, { foreignKey: 'mainId', as: 'main' });
PurchaseOrderMain.hasMany(PurchaseOrderLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
PurchaseOrderLineLedgers.belongsTo(PurchaseOrderMain, { foreignKey: 'mainId', as: 'main' });
PurchaseOrderMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
PurchaseOrderMain.belongsTo(User, { foreignKey: 'modifiedBy', as: 'modifier' });
PurchaseOrderMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
PurchaseOrderMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
PurchaseOrderMain.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
PurchaseOrderMain.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
PurchaseOrderLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
PurchaseOrderLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
PurchaseOrderLineItems.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
PurchaseOrderLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// Purchase Voucher (Invoice): Similar pattern
PurchaseVoucherMain.hasMany(PurchaseVoucherLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
PurchaseVoucherLineItems.belongsTo(PurchaseVoucherMain, { foreignKey: 'mainId', as: 'main' });
PurchaseVoucherMain.hasMany(PurchaseVoucherLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
PurchaseVoucherLineLedgers.belongsTo(PurchaseVoucherMain, { foreignKey: 'mainId', as: 'main' });
PurchaseVoucherMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
PurchaseVoucherMain.belongsTo(User, { foreignKey: 'modifiedBy', as: 'modifier' });
PurchaseVoucherMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
PurchaseVoucherMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
PurchaseVoucherMain.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
PurchaseVoucherMain.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
PurchaseVoucherLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
PurchaseVoucherLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
PurchaseVoucherLineItems.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
PurchaseVoucherLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// Receipt Note, Debit Note (similar patterns - abbreviated for brevity)
ReceiptNoteMain.hasMany(ReceiptNoteLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
ReceiptNoteLineItems.belongsTo(ReceiptNoteMain, { foreignKey: 'mainId', as: 'main' });
ReceiptNoteMain.hasMany(ReceiptNoteLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
ReceiptNoteLineLedgers.belongsTo(ReceiptNoteMain, { foreignKey: 'mainId', as: 'main' });
ReceiptNoteMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
ReceiptNoteMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
ReceiptNoteMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
ReceiptNoteLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
ReceiptNoteLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
ReceiptNoteLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

DebitNoteMain.hasMany(DebitNoteLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
DebitNoteLineItems.belongsTo(DebitNoteMain, { foreignKey: 'mainId', as: 'main' });
DebitNoteMain.hasMany(DebitNoteLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
DebitNoteLineLedgers.belongsTo(DebitNoteMain, { foreignKey: 'mainId', as: 'main' });
DebitNoteMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
DebitNoteMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
DebitNoteMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
DebitNoteLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
DebitNoteLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
DebitNoteLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// ============ FINANCIAL VOUCHERS ASSOCIATIONS ============

// Payment Voucher: Main → LineLedgers (no LineItems)
PaymentVoucherMain.hasMany(PaymentVoucherLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
PaymentVoucherLineLedgers.belongsTo(PaymentVoucherMain, { foreignKey: 'mainId', as: 'main' });
PaymentVoucherMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
PaymentVoucherMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
PaymentVoucherMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
PaymentVoucherMain.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
PaymentVoucherLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// Receipt Voucher
ReceiptVoucherMain.hasMany(ReceiptVoucherLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
ReceiptVoucherLineLedgers.belongsTo(ReceiptVoucherMain, { foreignKey: 'mainId', as: 'main' });
ReceiptVoucherMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
ReceiptVoucherMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
ReceiptVoucherMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
ReceiptVoucherMain.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
ReceiptVoucherLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// Journal Register (no contact)
JournalRegisterMain.hasMany(JournalRegisterLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
JournalRegisterLineLedgers.belongsTo(JournalRegisterMain, { foreignKey: 'mainId', as: 'main' });
JournalRegisterMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
JournalRegisterMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
JournalRegisterLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// Contra Voucher (no contact, no ledger)
ContraVoucherMain.hasMany(ContraVoucherLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
ContraVoucherLineLedgers.belongsTo(ContraVoucherMain, { foreignKey: 'mainId', as: 'main' });
ContraVoucherMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
ContraVoucherMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
ContraVoucherLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// ============ STOCK MANAGEMENT ASSOCIATIONS ============

// Current Stock Entry, Stock Journal, etc (no ledgers, only line items)
CurrentStockEntryMain.hasMany(CurrentStockEntryLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
CurrentStockEntryLineItems.belongsTo(CurrentStockEntryMain, { foreignKey: 'mainId', as: 'main' });
CurrentStockEntryMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
CurrentStockEntryMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
CurrentStockEntryMain.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });
CurrentStockEntryLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
CurrentStockEntryLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
CurrentStockEntryLineItems.belongsTo(Godown, { foreignKey: 'godownId', as: 'godown' });

StockJournalMain.hasMany(StockJournalLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
StockJournalLineItems.belongsTo(StockJournalMain, { foreignKey: 'mainId', as: 'main' });
StockJournalMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
StockJournalMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
StockJournalLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
StockJournalLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });

// Godown Transfer (special: has from_godown_id and to_godown_id)
GodownTransferMain.hasMany(GodownTransferLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
GodownTransferLineItems.belongsTo(GodownTransferMain, { foreignKey: 'mainId', as: 'main' });
GodownTransferMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
GodownTransferMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
GodownTransferMain.belongsTo(Godown, { foreignKey: 'fromGodownId', as: 'fromGodown' });
GodownTransferMain.belongsTo(Godown, { foreignKey: 'toGodownId', as: 'toGodown' });
GodownTransferLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
GodownTransferLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });

WastageEntriesMain.hasMany(WastageEntriesLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
WastageEntriesLineItems.belongsTo(WastageEntriesMain, { foreignKey: 'mainId', as: 'main' });
WastageEntriesMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
WastageEntriesMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
WastageEntriesLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
WastageEntriesLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });

StockIssueRequestMain.hasMany(StockIssueRequestLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
StockIssueRequestLineItems.belongsTo(StockIssueRequestMain, { foreignKey: 'mainId', as: 'main' });
StockIssueRequestMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
StockIssueRequestMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
StockIssueRequestLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
StockIssueRequestLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });

// ============ PRODUCTION & OTHERS ASSOCIATIONS ============

WorkOrderMain.hasMany(WorkOrderLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
WorkOrderLineItems.belongsTo(WorkOrderMain, { foreignKey: 'mainId', as: 'main' });
WorkOrderMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
WorkOrderMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
WorkOrderLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
WorkOrderLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });

QuotationsMain.hasMany(QuotationsLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
QuotationsLineItems.belongsTo(QuotationsMain, { foreignKey: 'mainId', as: 'main' });
QuotationsMain.hasMany(QuotationsLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
QuotationsLineLedgers.belongsTo(QuotationsMain, { foreignKey: 'mainId', as: 'main' });
QuotationsMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
QuotationsMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
QuotationsMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
QuotationsMain.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
QuotationsLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
QuotationsLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
QuotationsLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

ProformaMain.hasMany(ProformaLineItems, { foreignKey: 'mainId', as: 'lineItems', onDelete: 'CASCADE' });
ProformaLineItems.belongsTo(ProformaMain, { foreignKey: 'mainId', as: 'main' });
ProformaMain.hasMany(ProformaLineLedgers, { foreignKey: 'mainId', as: 'ledgerEntries', onDelete: 'CASCADE' });
ProformaLineLedgers.belongsTo(ProformaMain, { foreignKey: 'mainId', as: 'main' });
ProformaMain.belongsTo(User, { foreignKey: 'createdBy', as: 'creator' });
ProformaMain.belongsTo(Branch, { foreignKey: 'branchId', as: 'branch' });
ProformaMain.belongsTo(Contact, { foreignKey: 'contactId', as: 'contact' });
ProformaMain.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });
ProformaLineItems.belongsTo(Item, { foreignKey: 'itemId', as: 'item' });
ProformaLineItems.belongsTo(Uom, { foreignKey: 'uomId', as: 'uom' });
ProformaLineLedgers.belongsTo(Ledger, { foreignKey: 'ledgerId', as: 'ledger' });

// =================================================================
// EXPORTS
// =================================================================

module.exports = {
    // Shared transaction connection used by the transaction controllers.
    sequelize: require('../config/database'),
    // Level 1: Independent Masters
    Company,
    Branch,
    FiscalYear,
    UserGroup,
    Department,
    Designation,
    Brand,
    ItemCategory,
    TaxMaster,
    Uom,
    InventoryGroup,
    Godown,
    Project,
    CostCenter,
    AccountGroup,
    PriceList,
    VoucherConfig,

    // Level 2: Dependent Masters
    User,
    Employee,
    EmployeeSalaryDetail,
    UomConversion,
    Item,
    ItemBatch,
    SkuProperty,
    MeasurementPoint,
    CustomerMeasurement,
    KandooraSetting,
    BranchVoucherConfig,
    TailorWorkOrder,
    TailorWorkOrderMeasurement,
    TailorWorkOrderMaterial,
    TailorWorkOrderReceipt,
    TailorWorkOrderPayment,
    SkuMaster,
    SkuMapping,
    ItemSku,
    BillOfMaterials,
    ProductionRoute,
    Contact,
    Ledger,
    Address,
    SalesRoute,
    PriceListEntry,

    // Level 3: Legacy Transactions
    Voucher,
    VoucherItem,
    VoucherLedger,
    VoucherShippingDetail,
    VoucherPaymentDetail,

    // Supporting Transaction Tables
    TransactionItems,
    BatchesMain,
    TransactionLedgers,
    BillToBillMapping,
    PaymentTransferDetails,
    VoucherExportMapping,
    ItemMapping,
    ShippingDetails,

    // Sales Cycle Transactions
    SalesOrderMain,
    SalesOrderLineItems,
    SalesOrderLineLedgers,
    SalesVoucherMain,
    SalesVoucherLineItems,
    SalesVoucherLineLedgers,
    DeliveryNoteMain,
    DeliveryNoteLineItems,
    DeliveryNoteLineLedgers,
    CreditNoteMain,
    CreditNoteLineItems,
    CreditNoteLineLedgers,

    // Purchase Cycle Transactions
    PurchaseOrderMain,
    PurchaseOrderLineItems,
    PurchaseOrderLineLedgers,
    PurchaseVoucherMain,
    PurchaseVoucherLineItems,
    PurchaseVoucherLineLedgers,
    ReceiptNoteMain,
    ReceiptNoteLineItems,
    ReceiptNoteLineLedgers,
    DebitNoteMain,
    DebitNoteLineItems,
    DebitNoteLineLedgers,

    // Financial Vouchers
    PaymentVoucherMain,
    PaymentVoucherLineLedgers,
    ReceiptVoucherMain,
    ReceiptVoucherLineLedgers,
    JournalRegisterMain,
    JournalRegisterLineLedgers,
    ContraVoucherMain,
    ContraVoucherLineLedgers,

    // Stock Management Transactions
    CurrentStockEntryMain,
    CurrentStockEntryLineItems,
    StockJournalMain,
    StockJournalLineItems,
    GodownTransferMain,
    GodownTransferLineItems,
    WastageEntriesMain,
    WastageEntriesLineItems,
    StockIssueRequestMain,
    StockIssueRequestLineItems,

    // Production & Others
    WorkOrderMain,
    WorkOrderLineItems,
    QuotationsMain,
    QuotationsLineItems,
    QuotationsLineLedgers,
    ProformaMain,
    ProformaLineItems,
    ProformaLineLedgers,

    // HR Transactions
    Attendance,
    Leave,
    PayrollTransaction,

    // Stock & Reporting
    StockLedger,
    BillWiseRecord
};
