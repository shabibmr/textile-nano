import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/cost_center.dart';

part 'cost_center_model.g.dart';

@JsonSerializable()
class CostCenterModel extends CostCenter {
  const CostCenterModel({
    required super.id,
    required super.name,
    super.code,
    super.parentCenterId,
  });

  factory CostCenterModel.fromJson(Map<String, dynamic> json) =>
      _$CostCenterModelFromJson(json);

  Map<String, dynamic> toJson() => _$CostCenterModelToJson(this);

  factory CostCenterModel.fromBackendJson(Map<String, dynamic> json) {
    return CostCenterModel(
      id: json['costCenterId'] as int,
      name: json['centerName'] as String,
      code: json['code'] as String?,
      parentCenterId: json['parentCenterId'] as int?,
    );
  }

  Map<String, dynamic> toBackendJson() {
    return {
      if (id != 0) 'costCenterId': id,
      'centerName': name,
      'code': code,
      'parentCenterId': parentCenterId,
    };
  }
}
