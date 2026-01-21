// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_invoice_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesInvoiceItemModel _$SalesInvoiceItemModelFromJson(
  Map<String, dynamic> json,
) => SalesInvoiceItemModel(
  id: json['id'] as String,
  item: SalesInvoiceItemModel._itemFromJson(json['item_id']),
  quantity: (json['quantity'] as num).toDouble(),
  rate: (json['rate'] as num).toDouble(),
  grossAmount: (json['gross_amount'] as num).toDouble(),
  discountPercent: (json['discount_percent'] as num?)?.toDouble() ?? 0.0,
  discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
  taxPercent: (json['tax_percent'] as num?)?.toDouble() ?? 0.0,
  taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0.0,
  netAmount: (json['net_amount'] as num).toDouble(),
  godown: SalesInvoiceItemModel._godownFromJson(json['godown_id']),
  batchNo: json['batch_no'] as String?,
  uom: SalesInvoiceItemModel._uomFromJson(json['uom_id']),
  description: json['description'] as String?,
);

Map<String, dynamic> _$SalesInvoiceItemModelToJson(
  SalesInvoiceItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'item_id': SalesInvoiceItemModel._itemToJson(instance.item),
  'quantity': instance.quantity,
  'rate': instance.rate,
  'gross_amount': instance.grossAmount,
  'discount_percent': instance.discountPercent,
  'discount_amount': instance.discountAmount,
  'tax_percent': instance.taxPercent,
  'tax_amount': instance.taxAmount,
  'net_amount': instance.netAmount,
  'godown_id': SalesInvoiceItemModel._godownToJson(instance.godown),
  'batch_no': instance.batchNo,
  'uom_id': SalesInvoiceItemModel._uomToJson(instance.uom),
  'description': instance.description,
};

SalesInvoiceModel _$SalesInvoiceModelFromJson(Map<String, dynamic> json) =>
    SalesInvoiceModel(
      id: json['id'] as String,
      voucherNo: json['voucher_no'] as String,
      voucherDate: DateTime.parse(json['voucher_date'] as String),
      customer: SalesInvoiceModel._contactFromJson(json['contact_id']),
      ledger: SalesInvoiceModel._ledgerFromJson(json['ledger_id']),
      items: (json['items'] as List<dynamic>)
          .map((e) => SalesInvoiceItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: json['status'] as String? ?? 'Draft',
      isCancelled: json['is_cancelled'] as bool? ?? false,
      totalAmount: (json['total_amount'] as num).toDouble(),
      subTotal: (json['sub_total'] as num).toDouble(),
      taxTotal: (json['tax_total'] as num?)?.toDouble() ?? 0.0,
      discountTotal: (json['discount_total'] as num?)?.toDouble() ?? 0.0,
      roundOff: (json['round_off'] as num?)?.toDouble() ?? 0.0,
      referenceNo: json['reference_no'] as String?,
      narration: json['narration'] as String?,
      branchId: (json['branch_id'] as num).toInt(),
      fiscalYear: json['fiscal_year'] as String,
      defaultGodown: SalesInvoiceModel._godownFromJson(json['godown_id']),
      currencyId: (json['currency_id'] as num?)?.toInt(),
      exchangeRate: (json['exchange_rate'] as num?)?.toDouble() ?? 1.0,
      createdOn: DateTime.parse(json['created_on'] as String),
      createdBy: (json['created_by'] as num).toInt(),
      modifiedOn: json['modified_on'] == null
          ? null
          : DateTime.parse(json['modified_on'] as String),
      modifiedBy: (json['modified_by'] as num?)?.toInt(),
    );

Map<String, dynamic> _$SalesInvoiceModelToJson(SalesInvoiceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'voucher_no': instance.voucherNo,
      'voucher_date': instance.voucherDate.toIso8601String(),
      'contact_id': SalesInvoiceModel._contactToJson(instance.customer),
      'ledger_id': SalesInvoiceModel._ledgerToJson(instance.ledger),
      'items': instance.items,
      'status': instance.status,
      'is_cancelled': instance.isCancelled,
      'total_amount': instance.totalAmount,
      'sub_total': instance.subTotal,
      'tax_total': instance.taxTotal,
      'discount_total': instance.discountTotal,
      'round_off': instance.roundOff,
      'reference_no': instance.referenceNo,
      'narration': instance.narration,
      'branch_id': instance.branchId,
      'fiscal_year': instance.fiscalYear,
      'godown_id': SalesInvoiceModel._godownToJson(instance.defaultGodown),
      'currency_id': instance.currencyId,
      'exchange_rate': instance.exchangeRate,
      'created_on': instance.createdOn.toIso8601String(),
      'created_by': instance.createdBy,
      'modified_on': instance.modifiedOn?.toIso8601String(),
      'modified_by': instance.modifiedBy,
    };
