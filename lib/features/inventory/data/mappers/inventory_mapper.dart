import '../models/item.dart' as model;
import '../models/uom.dart' as model;
import '../models/brand.dart' as model;
import '../models/item_category.dart' as model;
import '../models/inventory_group.dart' as model;
import '../models/tax_master.dart' as model;
import '../models/godown.dart' as model;
import '../../domain/entities/item.dart' as entity;
import '../../domain/entities/uom.dart' as entity;
import '../../domain/entities/brand.dart' as entity;
import '../../domain/entities/item_category.dart' as entity;
import '../../domain/entities/inventory_group.dart' as entity;
import '../../domain/entities/tax_master.dart' as entity;
import '../../domain/entities/godown.dart' as entity;

/// Mappers to convert between data models and domain entities
class InventoryMapper {
  // Item mappers
  static entity.Item itemToEntity(model.Item model) {
    return entity.Item(
      id: model.itemId,
      name: model.itemName,
      nameLocal: model.itemNameLocal,
      code: model.itemCode,
      skuCode: model.skuCode,
      barcode: model.barcode,
      group: inventoryGroupToEntity(model.group),
      category: itemCategoryToEntity(model.category),
      brand: brandToEntity(model.brand),
      defaultUom: model.defaultUom != null ? uomToEntity(model.defaultUom!) : null,
      tax: taxMasterToEntity(model.tax),
      godown: godownToEntity(model.godown),
      description: model.description,
      hsnCode: model.hsnCode,
      standardCost: model.stdCost,
      defaultPrice: model.defaultPrice,
      reorderLevel: model.reorderLevel,
      shelfLifeDays: model.shelfLifeDays,
      warrantyDays: model.warrantyDays,
      weight: model.weight,
      isSalesItem: model.isSalesItem,
      isPurchaseItem: model.isPurchaseItem,
      isStockMonitored: model.isStockMonitored,
      isBatchProcessed: model.isBatchProcessed,
      isSerialNumbered: model.isSerialNumbered,
      isActive: model.isActive,
      displayImageUrl: model.displayImageUrl,
    );
  }

  static model.Item itemToModel(entity.Item entity) {
    return model.Item(
      itemId: entity.id,
      itemName: entity.name,
      itemNameLocal: entity.nameLocal,
      itemCode: entity.code,
      skuCode: entity.skuCode,
      barcode: entity.barcode,
      group: inventoryGroupToModel(entity.group),
      category: itemCategoryToModel(entity.category),
      brand: brandToModel(entity.brand),
      defaultUom: entity.defaultUom != null ? uomToModel(entity.defaultUom!) : null,
      tax: taxMasterToModel(entity.tax),
      godown: godownToModel(entity.godown),
      description: entity.description,
      hsnCode: entity.hsnCode,
      stdCost: entity.standardCost,
      defaultPrice: entity.defaultPrice,
      reorderLevel: entity.reorderLevel,
      shelfLifeDays: entity.shelfLifeDays,
      warrantyDays: entity.warrantyDays,
      weight: entity.weight,
      isSalesItem: entity.isSalesItem,
      isPurchaseItem: entity.isPurchaseItem,
      isStockMonitored: entity.isStockMonitored,
      isBatchProcessed: entity.isBatchProcessed,
      isSerialNumbered: entity.isSerialNumbered,
      isActive: entity.isActive,
      displayImageUrl: entity.displayImageUrl,
    );
  }

  // Uom mappers
  static entity.Uom uomToEntity(model.Uom model) {
    return entity.Uom(
      id: model.uomId,
      name: model.uomName,
      symbol: model.uomSymbol ?? '',
      decimalPoints: model.decimalPoints,
    );
  }

  static model.Uom uomToModel(entity.Uom entity) {
    return model.Uom(
      uomId: entity.id,
      uomName: entity.name,
      uomSymbol: entity.symbol,
      decimalPoints: entity.decimalPoints,
    );
  }

  // Brand mappers
  static entity.Brand? brandToEntity(model.Brand? model) {
    if (model == null) return null;
    return entity.Brand(
      id: model.brandId,
      name: model.brandName,
    );
  }

  static model.Brand? brandToModel(entity.Brand? entity) {
    if (entity == null) return null;
    return model.Brand(
      brandId: entity.id,
      brandName: entity.name,
    );
  }

  // ItemCategory mappers
  static entity.ItemCategory? itemCategoryToEntity(model.ItemCategory? model) {
    if (model == null) return null;
    return entity.ItemCategory(
      id: model.categoryId,
      name: model.categoryName,
      parent: model.parent != null ? itemCategoryToEntity(model.parent) : null,
    );
  }

  static model.ItemCategory? itemCategoryToModel(entity.ItemCategory? entity) {
    if (entity == null) return null;
    return model.ItemCategory(
      categoryId: entity.id,
      categoryName: entity.name,
      parent: entity.parent != null ? itemCategoryToModel(entity.parent) : null,
    );
  }

  // InventoryGroup mappers
  static entity.InventoryGroup? inventoryGroupToEntity(model.InventoryGroup? model) {
    if (model == null) return null;
    return entity.InventoryGroup(
      id: model.groupId,
      name: model.groupName,
      parent: model.parent != null ? inventoryGroupToEntity(model.parent) : null,
    );
  }

  static model.InventoryGroup? inventoryGroupToModel(entity.InventoryGroup? entity) {
    if (entity == null) return null;
    return model.InventoryGroup(
      groupId: entity.id,
      groupName: entity.name,
      parent: entity.parent != null ? inventoryGroupToModel(entity.parent) : null,
    );
  }

  // TaxMaster mappers
  static entity.TaxMaster? taxMasterToEntity(model.TaxMaster? model) {
    if (model == null) return null;
    return entity.TaxMaster(
      id: model.taxId,
      taxName: model.taxName,
      taxType: model.taxType,
      taxRate: model.taxRate,
      cgstRate: model.cgstRate,
      sgstRate: model.sgstRate,
      igstRate: model.igstRate,
      cessRate: model.cessRate,
      isActive: model.isActive,
    );
  }

  static model.TaxMaster? taxMasterToModel(entity.TaxMaster? entity) {
    if (entity == null) return null;
    return model.TaxMaster(
      taxId: entity.id,
      taxName: entity.taxName,
      taxType: entity.taxType,
      taxRate: entity.taxRate,
      cgstRate: entity.cgstRate,
      sgstRate: entity.sgstRate,
      igstRate: entity.igstRate,
      cessRate: entity.cessRate,
      isActive: entity.isActive,
    );
  }

  static entity.Godown? godownToEntity(model.Godown? model) {
    if (model == null) return null;
    return entity.Godown(
      id: model.godownId,
      godownName: model.godownName,
      address: model.address,
      contactPerson: model.contactPerson,
      contactNumber: model.contactNumber,
      isDefault: model.isDefault,
      isActive: model.isActive,
      isProductionUnit: model.isProductionUnit,
      isProfitCentre: model.isProfitCentre,
    );
  }

  static model.Godown? godownToModel(entity.Godown? entity) {
    if (entity == null) return null;
    return model.Godown(
      godownId: entity.id,
      godownName: entity.godownName,
      address: entity.address,
      contactPerson: entity.contactPerson,
      contactNumber: entity.contactNumber,
      isDefault: entity.isDefault,
      isActive: entity.isActive,
      isProductionUnit: entity.isProductionUnit,
      isProfitCentre: entity.isProfitCentre,
    );
  }
}
