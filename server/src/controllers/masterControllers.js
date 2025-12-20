const createController = require('./genericController');
const {
    Department, Designation, Brand, ItemCategory, TaxMaster,
    InventoryGroup, Godown, Project, CostCenter, AccountGroup,
    PriceList, VoucherConfig, UserGroup
} = require('../models');

module.exports = {
    departmentController: createController(Department, 'Department', 'deptId'),
    designationController: createController(Designation, 'Designation', 'designationId'),
    brandController: createController(Brand, 'Brand', 'brandId'),
    itemCategoryController: createController(ItemCategory, 'ItemCategory', 'categoryId'),
    taxMasterController: createController(TaxMaster, 'TaxMaster', 'taxId'),
    inventoryGroupController: createController(InventoryGroup, 'InventoryGroup', 'groupId'),
    godownController: createController(Godown, 'Godown', 'godownId'),
    projectController: createController(Project, 'Project', 'projectId'),
    costCenterController: createController(CostCenter, 'CostCenter', 'costCenterId'),
    accountGroupController: createController(AccountGroup, 'AccountGroup', 'groupId'),
    priceListController: createController(PriceList, 'PriceList', 'priceListId'),
    voucherConfigController: createController(VoucherConfig, 'VoucherConfig', 'voucherTypeId'),
    userGroupController: createController(UserGroup, 'UserGroup', 'groupId')
};
