import 'package:equatable/equatable.dart';

class Designation extends Equatable {
  final int id;
  final String name;
  final int? parentDesignationId;
  final String? description;

  const Designation({
    required this.id,
    required this.name,
    this.parentDesignationId,
    this.description,
  });

  @override
  List<Object?> get props => [id, name, parentDesignationId, description];
}
