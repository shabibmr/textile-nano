import 'package:equatable/equatable.dart';

class Department extends Equatable {
  final int id;
  final String name;
  final int? headEmployeeId;

  const Department({required this.id, required this.name, this.headEmployeeId});

  @override
  List<Object?> get props => [id, name, headEmployeeId];
}
