import 'package:json_annotation/json_annotation.dart';

part 'designation.g.dart';

@JsonSerializable()
class Designation {
  @JsonKey(name: 'designation_id')
  final int? designationId;

  @JsonKey(name: 'designation_name')
  final String designationName;

  @JsonKey(
    name: 'parent_designation_id',
    fromJson: _parentFromJson,
    toJson: _parentToJson,
  )
  final Designation? parent;

  @JsonKey(name: 'description')
  final String? description;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  const Designation({
    this.designationId,
    required this.designationName,
    this.parent,
    this.description,
    this.createdAt,
  });

  // JSON converter helpers
  static Designation? _parentFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return Designation.fromJson(json);
    if (json is int) return Designation(designationId: json, designationName: '');
    return null;
  }

  static dynamic _parentToJson(Designation? parent) => parent?.designationId;

  factory Designation.fromJson(Map<String, dynamic> json) =>
      _$DesignationFromJson(json);

  Map<String, dynamic> toJson() => _$DesignationToJson(this);

  Designation copyWith({
    int? designationId,
    String? designationName,
    Designation? parent,
    String? description,
    DateTime? createdAt,
  }) {
    return Designation(
      designationId: designationId ?? this.designationId,
      designationName: designationName ?? this.designationName,
      parent: parent ?? this.parent,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
