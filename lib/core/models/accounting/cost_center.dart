import 'package:json_annotation/json_annotation.dart';

part 'cost_center.g.dart';

@JsonSerializable()
class CostCenter {
  @JsonKey(name: 'cost_center_id')
  final int? costCenterId;

  @JsonKey(name: 'center_name')
  final String centerName;

  @JsonKey(name: 'code')
  final String? code;

  @JsonKey(
    name: 'parent_center_id',
    fromJson: _parentFromJson,
    toJson: _parentToJson,
  )
  final CostCenter? parent;

  const CostCenter({
    this.costCenterId,
    required this.centerName,
    this.code,
    this.parent,
  });

  // JSON converter helpers
  static CostCenter? _parentFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return CostCenter.fromJson(json);
    if (json is int) return CostCenter(costCenterId: json, centerName: '');
    return null;
  }

  static dynamic _parentToJson(CostCenter? parent) => parent?.costCenterId;

  factory CostCenter.fromJson(Map<String, dynamic> json) =>
      _$CostCenterFromJson(json);

  Map<String, dynamic> toJson() => _$CostCenterToJson(this);

  CostCenter copyWith({
    int? costCenterId,
    String? centerName,
    String? code,
    CostCenter? parent,
  }) {
    return CostCenter(
      costCenterId: costCenterId ?? this.costCenterId,
      centerName: centerName ?? this.centerName,
      code: code ?? this.code,
      parent: parent ?? this.parent,
    );
  }
}
