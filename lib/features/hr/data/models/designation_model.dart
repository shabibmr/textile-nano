import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/designation.dart';

part 'designation_model.g.dart';

@JsonSerializable()
class DesignationModel extends Designation {
  const DesignationModel({
    required super.id,
    required super.name,
    super.parentDesignationId,
    super.description,
  });

  factory DesignationModel.fromJson(Map<String, dynamic> json) =>
      _$DesignationModelFromJson(json);

  Map<String, dynamic> toJson() => _$DesignationModelToJson(this);

  factory DesignationModel.fromBackendJson(Map<String, dynamic> json) {
    return DesignationModel(
      id: json['designationId'] as int,
      name: json['designationName'] as String,
      parentDesignationId: json['parentDesignationId'] as int?,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toBackendJson() {
    return {
      if (id != 0) 'designationId': id,
      'designationName': name,
      'parentDesignationId': parentDesignationId,
      'description': description,
    };
  }
}
