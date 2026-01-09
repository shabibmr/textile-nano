const createRoutes = require('./createRoutes');
const {
    companyController,
    branchController,
    departmentController,
    designationController,
    brandController,
    itemCategoryController,
    taxMasterController,
    inventoryGroupController,
    godownController,
    projectController,
    costCenterController,
    accountGroupController,
    priceListController,
    voucherConfigController,
    userGroupController,
    skuMasterController,
    skuMappingController,
    itemSkuController,
    bomController,
    uomConversionController,
    productionRouteController
} = require('../controllers/masterControllers');

module.exports = {
    companyRoutes: createRoutes(companyController),
    branchRoutes: createRoutes(branchController),
    departmentRoutes: createRoutes(departmentController),
    designationRoutes: createRoutes(designationController),
    brandRoutes: createRoutes(brandController),
    itemCategoryRoutes: createRoutes(itemCategoryController),
    taxMasterRoutes: createRoutes(taxMasterController),
    inventoryGroupRoutes: createRoutes(inventoryGroupController),
    godownRoutes: createRoutes(godownController),
    projectRoutes: createRoutes(projectController),
    costCenterRoutes: createRoutes(costCenterController),
    accountGroupRoutes: createRoutes(accountGroupController),
    priceListRoutes: createRoutes(priceListController),
    voucherConfigRoutes: createRoutes(voucherConfigController),
    userGroupRoutes: createRoutes(userGroupController),
    // New inventory routes
    skuMasterRoutes: createRoutes(skuMasterController),
    skuMappingRoutes: createRoutes(skuMappingController),
    itemSkuRoutes: createRoutes(itemSkuController),
    bomRoutes: createRoutes(bomController),
    uomConversionRoutes: createRoutes(uomConversionController),
    productionRouteRoutes: createRoutes(productionRouteController)
};
