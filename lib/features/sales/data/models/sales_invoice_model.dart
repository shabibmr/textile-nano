import 'package:json_annotation/json_annotation.dart';
import '../../../inventory/data/models/item.dart';
import '../../../inventory/data/models/godown.dart';
import '../../../inventory/data/models/uom.dart';
import '../../../accounts/data/models/account_model.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../../contacts/data/models/contact_model.dart';
import '../../../contacts/domain/entities/contact.dart';

part 'sales_invoice_model.g.dart';

@JsonSerializable()
class SalesInvoiceItemModel {
  final String id;

  @JsonKey(name: 'item_id', fromJson: _itemFromJson, toJson: _itemToJson)
  final Item item;

  final double quantity;
  final double rate;

  @JsonKey(name: 'gross_amount')
  final double grossAmount;

  @JsonKey(name: 'discount_percent')
  final double discountPercent;

  @JsonKey(name: 'discount_amount')
  final double discountAmount;

  @JsonKey(name: 'tax_percent')
  final double taxPercent;

  @JsonKey(name: 'tax_amount')
  final double taxAmount;

  @JsonKey(name: 'net_amount')
  final double netAmount;

  @JsonKey(name: 'godown_id', fromJson: _godownFromJson, toJson: _godownToJson)
  final Godown godown;

  @JsonKey(name: 'batch_no')
  final String? batchNo;

  @JsonKey(name: 'uom_id', fromJson: _uomFromJson, toJson: _uomToJson)
  final Uom uom;

  final String? description;

  const SalesInvoiceItemModel({
    required this.id,
    required this.item,
    required this.quantity,
    required this.rate,
    required this.grossAmount,
    this.discountPercent = 0.0,
    this.discountAmount = 0.0,
    this.taxPercent = 0.0,
    this.taxAmount = 0.0,
    required this.netAmount,
    required this.godown,
    this.batchNo,
    required this.uom,
    this.description,
  });

  // JSON converter helpers
  static Item _itemFromJson(dynamic json) {
    if (json is Map<String, dynamic>) return Item.fromJson(json);
    if (json is int) return Item(itemId: json, itemName: '');
    throw FormatException('Invalid item data');
  }

  static dynamic _itemToJson(Item item) => item.itemId;

  static Godown _godownFromJson(dynamic json) {
    if (json is Map<String, dynamic>) return Godown.fromJson(json);
    if (json is int) return Godown(godownId: json);
    throw FormatException('Invalid godown data');
  }

  static dynamic _godownToJson(Godown godown) => godown.godownId;

  static Uom _uomFromJson(dynamic json) {
    if (json is Map<String, dynamic>) return Uom.fromJson(json);
    if (json is int) return Uom(uomId: json, uomName: '', decimalPoints: 0);
    throw FormatException('Invalid UOM data');
  }

  static dynamic _uomToJson(Uom uom) => uom.uomId;

  factory SalesInvoiceItemModel.fromJson(Map<String, dynamic> json) =>
      _$SalesInvoiceItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$SalesInvoiceItemModelToJson(this);
}

@JsonSerializable()
class SalesInvoiceModel {
  final String id;

  @JsonKey(name: 'voucher_no')
  final String voucherNo;

  @JsonKey(name: 'voucher_date')
  final DateTime voucherDate;

  @JsonKey(
    name: 'contact_id',
    fromJson: _contactFromJson,
    toJson: _contactToJson,
  )
  final ContactModel customer;

  @JsonKey(name: 'ledger_id', fromJson: _ledgerFromJson, toJson: _ledgerToJson)
  final AccountModel? ledger;

  final List<SalesInvoiceItemModel> items;
  final String status;

  @JsonKey(name: 'is_cancelled')
  final bool isCancelled;

  @JsonKey(name: 'total_amount')
  final double totalAmount;

  @JsonKey(name: 'sub_total')
  final double subTotal;

  @JsonKey(name: 'tax_total')
  final double taxTotal;

  @JsonKey(name: 'discount_total')
  final double discountTotal;

  @JsonKey(name: 'round_off')
  final double roundOff;

  @JsonKey(name: 'reference_no')
  final String? referenceNo;

  final String? narration;

  @JsonKey(name: 'branch_id')
  final int branchId;

  @JsonKey(name: 'fiscal_year')
  final String fiscalYear;

  @JsonKey(name: 'godown_id', fromJson: _godownFromJson, toJson: _godownToJson)
  final Godown? defaultGodown;

  @JsonKey(name: 'currency_id')
  final int? currencyId;

  @JsonKey(name: 'exchange_rate')
  final double exchangeRate;

  @JsonKey(name: 'created_on')
  final DateTime createdOn;

  @JsonKey(name: 'created_by')
  final int createdBy;

  @JsonKey(name: 'modified_on')
  final DateTime? modifiedOn;

  @JsonKey(name: 'modified_by')
  final int? modifiedBy;

  const SalesInvoiceModel({
    required this.id,
    required this.voucherNo,
    required this.voucherDate,
    required this.customer,
    this.ledger,
    required this.items,
    this.status = 'Draft',
    this.isCancelled = false,
    required this.totalAmount,
    required this.subTotal,
    this.taxTotal = 0.0,
    this.discountTotal = 0.0,
    this.roundOff = 0.0,
    this.referenceNo,
    this.narration,
    required this.branchId,
    required this.fiscalYear,
    this.defaultGodown,
    this.currencyId,
    this.exchangeRate = 1.0,
    required this.createdOn,
    required this.createdBy,
    this.modifiedOn,
    this.modifiedBy,
  });

  // JSON converter helpers
  static ContactModel _contactFromJson(dynamic json) {
    if (json is Map<String, dynamic>) return ContactModel.fromJson(json);
    if (json is int) {
      return ContactModel(
        id: json.toString(),
        name: '',
        type: ContactType.customer,
      );
    }
    throw FormatException('Invalid contact data');
  }

  static dynamic _contactToJson(ContactModel contact) => contact.id;

  static AccountModel? _ledgerFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return AccountModel.fromJson(json);
    if (json is int) {
      return AccountModel(
        id: json.toString(),
        name: '',
        code: '',
        type: AccountType.asset,
      );
    }
    return null;
  }

  static dynamic _ledgerToJson(AccountModel? ledger) => ledger?.id;

  static Godown? _godownFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return Godown.fromJson(json);
    if (json is int) return Godown(godownId: json);
    return null;
  }

  static dynamic _godownToJson(Godown? godown) => godown?.godownId;

  factory SalesInvoiceModel.fromJson(Map<String, dynamic> json) =>
      _$SalesInvoiceModelFromJson(json);

  Map<String, dynamic> toJson() => _$SalesInvoiceModelToJson(this);
}
