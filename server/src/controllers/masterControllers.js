const createController = require('./genericController');
const {
    Company, Branch,
    Department, Designation, Brand, ItemCategory, TaxMaster,
    InventoryGroup, Godown, Project, CostCenter, AccountGroup,
    PriceList, VoucherConfig, UserGroup,
    SkuMaster, SkuMapping, ItemSku, BillOfMaterials, UomConversion, ProductionRoute
} = require('../models');

module.exports = {
    companyController: createController(Company, 'Company', 'companyId'),
    branchController: createController(Branch, 'Branch', 'branchId'),
    departmentController: createController(Department, 'Department', 'deptId', { keys: 'attribute' }),
    designationController: createController(Designation, 'Designation', 'designationId', { keys: 'attribute' }),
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
    userGroupController: createController(UserGroup, 'UserGroup', 'groupId', { keys: 'attribute' }),
    // New SKU and Production controllers
    skuMasterController: createController(SkuMaster, 'SkuMaster', 'skuId'),
    skuMappingController: createController(SkuMapping, 'SkuMapping', 'skuId'),
    itemSkuController: createController(ItemSku, 'ItemSku', 'itemSkuId'),
    bomController: createController(BillOfMaterials, 'BillOfMaterials', 'finishedItemId'),
    uomConversionController: createController(UomConversion, 'UomConversion', 'uomConvId'),
    productionRouteController: createController(ProductionRoute, 'ProductionRoute', 'prodRouteId')
};
