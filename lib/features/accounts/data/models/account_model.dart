import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/account.dart';

part 'account_model.g.dart';

@JsonSerializable()
class AccountModel {
  final String id;
  final String name;
  final String code;
  final AccountType type;
  final String? parentAccountId;
  final String? description;
  final double currentBalance;
  final bool isActive;

  AccountModel({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    this.parentAccountId,
    this.description,
    this.currentBalance = 0.0,
    this.isActive = true,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) =>
      _$AccountModelFromJson(json);

  Map<String, dynamic> toJson() => _$AccountModelToJson(this);

  factory AccountModel.fromEntity(Account account) {
    return AccountModel(
      id: account.id,
      name: account.name,
      code: account.code,
      type: account.type,
      parentAccountId: account.parentAccountId,
      description: account.description,
      currentBalance: account.currentBalance,
      isActive: account.isActive,
    );
  }

  Account toEntity() {
    return Account(
      id: id,
      name: name,
      code: code,
      type: type,
      parentAccountId: parentAccountId,
      description: description,
      currentBalance: currentBalance,
      isActive: isActive,
    );
  }
}
