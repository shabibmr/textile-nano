// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_batch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ItemBatch _$ItemBatchFromJson(Map<String, dynamic> json) => ItemBatch(
  batchId: (json['batch_id'] as num?)?.toInt(),
  item: ItemBatch._itemFromJson(json['item_id']),
  batchNo: json['batch_no'] as String,
  mfgDate: json['mfg_date'] == null
      ? null
      : DateTime.parse(json['mfg_date'] as String),
  expiryDate: json['expiry_date'] == null
      ? null
      : DateTime.parse(json['expiry_date'] as String),
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$ItemBatchToJson(ItemBatch instance) => <String, dynamic>{
  'batch_id': instance.batchId,
  'item_id': ItemBatch._itemToJson(instance.item),
  'batch_no': instance.batchNo,
  'mfg_date': instance.mfgDate?.toIso8601String(),
  'expiry_date': instance.expiryDate?.toIso8601String(),
  'is_active': instance.isActive,
};
