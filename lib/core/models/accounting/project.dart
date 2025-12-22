import 'package:json_annotation/json_annotation.dart';

part 'project.g.dart';

enum ProjectStatus {
  @JsonValue('Active')
  active,
  @JsonValue('Completed')
  completed,
  @JsonValue('OnHold')
  onHold,
}

@JsonSerializable()
class Project {
  @JsonKey(name: 'project_id')
  final int? projectId;

  @JsonKey(name: 'project_name')
  final String projectName;

  @JsonKey(name: 'start_date')
  final DateTime? startDate;

  @JsonKey(name: 'end_date')
  final DateTime? endDate;

  @JsonKey(name: 'status')
  final ProjectStatus status;

  @JsonKey(name: 'description')
  final String? description;

  const Project({
    this.projectId,
    required this.projectName,
    this.startDate,
    this.endDate,
    this.status = ProjectStatus.active,
    this.description,
  });

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectToJson(this);

  Project copyWith({
    int? projectId,
    String? projectName,
    DateTime? startDate,
    DateTime? endDate,
    ProjectStatus? status,
    String? description,
  }) {
    return Project(
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      description: description ?? this.description,
    );
  }
}
