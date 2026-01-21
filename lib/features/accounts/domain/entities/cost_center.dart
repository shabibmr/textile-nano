import 'package:equatable/equatable.dart';

class CostCenter extends Equatable {
  final int id;
  final String name;
  final String? code;
  final int? parentCenterId;

  const CostCenter({
    required this.id,
    required this.name,
    this.code,
    this.parentCenterId,
  });

  @override
  List<Object?> get props => [id, name, code, parentCenterId];
}
