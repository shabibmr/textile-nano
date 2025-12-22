// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bill_of_materials.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BillOfMaterials _$BillOfMaterialsFromJson(Map<String, dynamic> json) =>
    BillOfMaterials(
      bomId: (json['bom_id'] as num?)?.toInt(),
      finishedItem: BillOfMaterials._finishedItemFromJson(
        json['finished_item_id'],
      ),
      rawItem: BillOfMaterials._rawItemFromJson(json['raw_item_id']),
      quantity: (json['quantity'] as num?)?.toDouble(),
      uom: BillOfMaterials._uomFromJson(json['uom_id']),
    );

Map<String, dynamic> _$BillOfMaterialsToJson(BillOfMaterials instance) =>
    <String, dynamic>{
      'bom_id': instance.bomId,
      'finished_item_id': BillOfMaterials._finishedItemToJson(
        instance.finishedItem,
      ),
      'raw_item_id': BillOfMaterials._rawItemToJson(instance.rawItem),
      'quantity': instance.quantity,
      'uom_id': BillOfMaterials._uomToJson(instance.uom),
    };
