const User = require('./User');
const Tenant = require('./Tenant');
const Account = require('./Account');
const Uom = require('./Uom');
const Product = require('./Product');
const Contact = require('./Contact');
const SalesOrder = require('./SalesOrder');
const SalesOrderItem = require('./SalesOrderItem');
const PurchaseOrder = require('./PurchaseOrder');
const PurchaseOrderItem = require('./PurchaseOrderItem');

// User and Tenant (Multi-tenancy)
User.belongsToMany(Tenant, { through: 'UserTenants', as: 'tenants' });
Tenant.belongsToMany(User, { through: 'UserTenants', as: 'users' });

// Tenant associations
Tenant.hasMany(Account, { foreignKey: 'tenantId' });
Account.belongsTo(Tenant, { foreignKey: 'tenantId' });

Tenant.hasMany(Uom, { foreignKey: 'tenantId' });
Uom.belongsTo(Tenant, { foreignKey: 'tenantId' });

Tenant.hasMany(Product, { foreignKey: 'tenantId' });
Product.belongsTo(Tenant, { foreignKey: 'tenantId' });

Tenant.hasMany(Contact, { foreignKey: 'tenantId' });
Contact.belongsTo(Tenant, { foreignKey: 'tenantId' });

Tenant.hasMany(SalesOrder, { foreignKey: 'tenantId' });
SalesOrder.belongsTo(Tenant, { foreignKey: 'tenantId' });

Tenant.hasMany(PurchaseOrder, { foreignKey: 'tenantId' });
PurchaseOrder.belongsTo(Tenant, { foreignKey: 'tenantId' });

// Master data associations
Uom.hasMany(Product, { foreignKey: 'uomId' });
Product.belongsTo(Uom, { foreignKey: 'uomId' });

// Sales Order associations
Contact.hasMany(SalesOrder, { foreignKey: 'customerId', as: 'salesOrders' });
SalesOrder.belongsTo(Contact, { foreignKey: 'customerId', as: 'customer' });

SalesOrder.hasMany(SalesOrderItem, { foreignKey: 'salesOrderId', as: 'items', onDelete: 'CASCADE' });
SalesOrderItem.belongsTo(SalesOrder, { foreignKey: 'salesOrderId' });

Product.hasMany(SalesOrderItem, { foreignKey: 'productId' });
SalesOrderItem.belongsTo(Product, { foreignKey: 'productId', as: 'product' });

// Purchase Order associations
Contact.hasMany(PurchaseOrder, { foreignKey: 'supplierId', as: 'purchaseOrders' });
PurchaseOrder.belongsTo(Contact, { foreignKey: 'supplierId', as: 'supplier' });

PurchaseOrder.hasMany(PurchaseOrderItem, { foreignKey: 'purchaseOrderId', as: 'items', onDelete: 'CASCADE' });
PurchaseOrderItem.belongsTo(PurchaseOrder, { foreignKey: 'purchaseOrderId' });

Product.hasMany(PurchaseOrderItem, { foreignKey: 'productId' });
PurchaseOrderItem.belongsTo(Product, { foreignKey: 'productId', as: 'product' });

module.exports = {
    User,
    Tenant,
    Account,
    Uom,
    Product,
    Contact,
    SalesOrder,
    SalesOrderItem,
    PurchaseOrder,
    PurchaseOrderItem
};
