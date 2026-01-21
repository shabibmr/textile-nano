import 'package:equatable/equatable.dart';
import '../../../contacts/domain/entities/contact.dart';
import '../../../inventory/domain/entities/item.dart';
import '../../../inventory/domain/entities/godown.dart';
import '../../../inventory/domain/entities/uom.dart';
import '../../../accounts/domain/entities/account.dart';

/// Status of a credit note
enum CreditNoteStatus {
  draft,
  posted,
  cancelled;

  String get displayName {
    switch (this) {
      case CreditNoteStatus.draft:
        return 'Draft';
      case CreditNoteStatus.posted:
        return 'Posted';
      case CreditNoteStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Line item in a credit note
class CreditNoteItem extends Equatable {
  final String id;
  final Item item;
  final double quantity;
  final double rate;
  final double grossAmount;
  final double discountPercent;
  final double discountAmount;
  final double taxPercent;
  final double taxAmount;
  final double netAmount;
  final Godown godown;
  final String? batchNo;
  final Uom uom;
  final String? description;
  final String? returnReason;

  const CreditNoteItem({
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
    this.returnReason,
  });

  /// Calculate net amount from gross, discount, and tax
  static double calculateNetAmount({
    required double grossAmount,
    required double discountAmount,
    required double taxAmount,
  }) {
    return grossAmount - discountAmount + taxAmount;
  }

  /// Create a copy with updated fields
  CreditNoteItem copyWith({
    String? id,
    Item? item,
    double? quantity,
    double? rate,
    double? grossAmount,
    double? discountPercent,
    double? discountAmount,
    double? taxPercent,
    double? taxAmount,
    double? netAmount,
    Godown? godown,
    String? batchNo,
    Uom? uom,
    String? description,
    String? returnReason,
  }) {
    return CreditNoteItem(
      id: id ?? this.id,
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      rate: rate ?? this.rate,
      grossAmount: grossAmount ?? this.grossAmount,
      discountPercent: discountPercent ?? this.discountPercent,
      discountAmount: discountAmount ?? this.discountAmount,
      taxPercent: taxPercent ?? this.taxPercent,
      taxAmount: taxAmount ?? this.taxAmount,
      netAmount: netAmount ?? this.netAmount,
      godown: godown ?? this.godown,
      batchNo: batchNo ?? this.batchNo,
      uom: uom ?? this.uom,
      description: description ?? this.description,
      returnReason: returnReason ?? this.returnReason,
    );
  }

  @override
  List<Object?> get props => [
    id,
    item,
    quantity,
    rate,
    grossAmount,
    discountPercent,
    discountAmount,
    taxPercent,
    taxAmount,
    netAmount,
    godown,
    batchNo,
    uom,
    description,
    returnReason,
  ];
}

/// Credit Note entity (Sales Return)
class CreditNote extends Equatable {
  final String id;
  final String voucherNo;
  final DateTime voucherDate;
  final Contact customer;
  final Account? ledger;
  final List<CreditNoteItem> items;
  final CreditNoteStatus status;
  final bool isCancelled;
  final double totalAmount;
  final double subTotal;
  final double taxTotal;
  final double discountTotal;
  final double roundOff;
  final String? referenceNo;
  final String? narration;
  final int branchId;
  final String fiscalYear;
  final Godown? defaultGodown;
  final String? originalInvoiceNo;
  final DateTime? originalInvoiceDate;
  final DateTime createdOn;
  final int createdBy;
  final DateTime? modifiedOn;
  final int? modifiedBy;

  const CreditNote({
    required this.id,
    required this.voucherNo,
    required this.voucherDate,
    required this.customer,
    this.ledger,
    required this.items,
    this.status = CreditNoteStatus.draft,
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
    this.originalInvoiceNo,
    this.originalInvoiceDate,
    required this.createdOn,
    required this.createdBy,
    this.modifiedOn,
    this.modifiedBy,
  });

  /// Calculate totals from line items
  factory CreditNote.fromItems({
    required String id,
    required String voucherNo,
    required DateTime voucherDate,
    required Contact customer,
    Account? ledger,
    required List<CreditNoteItem> items,
    CreditNoteStatus status = CreditNoteStatus.draft,
    bool isCancelled = false,
    double roundOff = 0.0,
    String? referenceNo,
    String? narration,
    required int branchId,
    required String fiscalYear,
    Godown? defaultGodown,
    String? originalInvoiceNo,
    DateTime? originalInvoiceDate,
    required DateTime createdOn,
    required int createdBy,
    DateTime? modifiedOn,
    int? modifiedBy,
  }) {
    final subTotal = items.fold<double>(
      0.0,
      (sum, item) => sum + item.grossAmount,
    );
    final taxTotal = items.fold<double>(
      0.0,
      (sum, item) => sum + item.taxAmount,
    );
    final discountTotal = items.fold<double>(
      0.0,
      (sum, item) => sum + item.discountAmount,
    );
    final totalAmount = subTotal - discountTotal + taxTotal + roundOff;

    return CreditNote(
      id: id,
      voucherNo: voucherNo,
      voucherDate: voucherDate,
      customer: customer,
      ledger: ledger,
      items: items,
      status: status,
      isCancelled: isCancelled,
      totalAmount: totalAmount,
      subTotal: subTotal,
      taxTotal: taxTotal,
      discountTotal: discountTotal,
      roundOff: roundOff,
      referenceNo: referenceNo,
      narration: narration,
      branchId: branchId,
      fiscalYear: fiscalYear,
      defaultGodown: defaultGodown,
      originalInvoiceNo: originalInvoiceNo,
      originalInvoiceDate: originalInvoiceDate,
      createdOn: createdOn,
      createdBy: createdBy,
      modifiedOn: modifiedOn,
      modifiedBy: modifiedBy,
    );
  }

  /// Create a copy with updated fields
  CreditNote copyWith({
    String? id,
    String? voucherNo,
    DateTime? voucherDate,
    Contact? customer,
    Account? ledger,
    List<CreditNoteItem>? items,
    CreditNoteStatus? status,
    bool? isCancelled,
    double? totalAmount,
    double? subTotal,
    double? taxTotal,
    double? discountTotal,
    double? roundOff,
    String? referenceNo,
    String? narration,
    int? branchId,
    String? fiscalYear,
    Godown? defaultGodown,
    String? originalInvoiceNo,
    DateTime? originalInvoiceDate,
    DateTime? createdOn,
    int? createdBy,
    DateTime? modifiedOn,
    int? modifiedBy,
  }) {
    return CreditNote(
      id: id ?? this.id,
      voucherNo: voucherNo ?? this.voucherNo,
      voucherDate: voucherDate ?? this.voucherDate,
      customer: customer ?? this.customer,
      ledger: ledger ?? this.ledger,
      items: items ?? this.items,
      status: status ?? this.status,
      isCancelled: isCancelled ?? this.isCancelled,
      totalAmount: totalAmount ?? this.totalAmount,
      subTotal: subTotal ?? this.subTotal,
      taxTotal: taxTotal ?? this.taxTotal,
      discountTotal: discountTotal ?? this.discountTotal,
      roundOff: roundOff ?? this.roundOff,
      referenceNo: referenceNo ?? this.referenceNo,
      narration: narration ?? this.narration,
      branchId: branchId ?? this.branchId,
      fiscalYear: fiscalYear ?? this.fiscalYear,
      defaultGodown: defaultGodown ?? this.defaultGodown,
      originalInvoiceNo: originalInvoiceNo ?? this.originalInvoiceNo,
      originalInvoiceDate: originalInvoiceDate ?? this.originalInvoiceDate,
      createdOn: createdOn ?? this.createdOn,
      createdBy: createdBy ?? this.createdBy,
      modifiedOn: modifiedOn ?? this.modifiedOn,
      modifiedBy: modifiedBy ?? this.modifiedBy,
    );
  }

  @override
  List<Object?> get props => [
    id,
    voucherNo,
    voucherDate,
    customer,
    ledger,
    items,
    status,
    isCancelled,
    totalAmount,
    subTotal,
    taxTotal,
    discountTotal,
    roundOff,
    referenceNo,
    narration,
    branchId,
    fiscalYear,
    defaultGodown,
    originalInvoiceNo,
    originalInvoiceDate,
    createdOn,
    createdBy,
    modifiedOn,
    modifiedBy,
  ];
}
