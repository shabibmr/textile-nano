import 'package:equatable/equatable.dart';

class UserGroup extends Equatable {
  final int id;
  final String name;
  final String? description;
  final bool isActive;

  const UserGroup({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [id, name, description, isActive];
}
