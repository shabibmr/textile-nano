// Import all models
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
const BillOfMaterials = require('./BillOfMaterials');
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

const Attendance = require('./Attendance');
const Leave = require('./Leave');
const PayrollTransaction = require('./PayrollTransaction');

const StockLedger = require('./StockLedger');
const BillWiseRecord = require('./BillWiseRecord');

// =================================================================
// LEVEL 1: INDEPENDENT MASTER ASSOCIATIONS
// =================================================================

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

// UomConversion → Uom (from and to)
UomConversion.belongsTo(Uom, { foreignKey: 'fromUomId', as: 'fromUom' });
UomConversion.belongsTo(Uom, { foreignKey: 'toUomId', as: 'toUom' });
Uom.hasMany(UomConversion, { foreignKey: 'fromUomId', as: 'conversionsFrom' });
Uom.hasMany(UomConversion, { foreignKey: 'toUomId', as: 'conversionsTo' });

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

// ItemBatch → Item
ItemBatch.belongsTo(Item, { foreignKey: 'itemId' });
Item.hasMany(ItemBatch, { foreignKey: 'itemId', as: 'batches' });

// SkuProperty → Item
SkuProperty.belongsTo(Item, { foreignKey: 'itemId' });
Item.hasMany(SkuProperty, { foreignKey: 'itemId', as: 'properties' });

// BillOfMaterials → Item (finished and raw)
BillOfMaterials.belongsTo(Item, { foreignKey: 'finishedItemId', as: 'finishedItem' });
BillOfMaterials.belongsTo(Item, { foreignKey: 'rawItemId', as: 'rawItem' });
Item.hasMany(BillOfMaterials, { foreignKey: 'finishedItemId', as: 'bomAsFinished' });
Item.hasMany(BillOfMaterials, { foreignKey: 'rawItemId', as: 'bomAsRaw' });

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
// EXPORTS
// =================================================================

module.exports = {
    // Level 1: Independent Masters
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
    BillOfMaterials,
    Contact,
    Ledger,
    Address,
    SalesRoute,
    PriceListEntry,

    // Level 3: Transactions
    Voucher,
    VoucherItem,
    VoucherLedger,
    VoucherShippingDetail,
    VoucherPaymentDetail,

    // HR Transactions
    Attendance,
    Leave,
    PayrollTransaction,

    // Stock & Reporting
    StockLedger,
    BillWiseRecord
};
