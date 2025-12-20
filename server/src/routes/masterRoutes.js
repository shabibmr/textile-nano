const createRoutes = require('./createRoutes');
const {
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
    userGroupController
} = require('../controllers/masterControllers');

module.exports = {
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
    userGroupRoutes: createRoutes(userGroupController)
};
