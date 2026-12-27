/// A tailor work order: one finished item for one customer and one tailor.
class WorkOrder {
  const WorkOrder({
    required this.id,
    required this.voucherNo,
    required this.status,
    required this.branchId,
    required this.customerContactId,
    required this.customerLedgerId,
    required this.tailorContactId,
    required this.tailorLedgerId,
    required this.customerPrice,
    required this.stitchingRate,
    required this.expectedDelivery,
    required this.finishedItemId,
    required this.customerAmountDue,
    required this.tailorAmountDue,
    this.measurements = const [],
    this.materials = const [],
    this.advances = const [],
    this.tailorPayments = const [],
    this.source,
  });

  final int id;
  final String voucherNo;

  /// Draft, Started, Completed, Delivered or Cancelled.
  final String status;
  final int branchId;
  final int customerContactId;
  final int customerLedgerId;
  final int tailorContactId;
  final int tailorLedgerId;
  final double customerPrice;
  final double stitchingRate;

  /// `yyyy-MM-dd`.
  final String expectedDelivery;
  final int finishedItemId;
  final double customerAmountDue;
  final double tailorAmountDue;
  final List<OrderMeasurement> measurements;
  final List<OrderMaterial> materials;
  final List<MoneyRecord> advances;
  final List<MoneyRecord> tailorPayments;

  /// The saved customer measurement the order was created from.
  final MeasurementSource? source;

  bool get isClosed => status == 'Delivered' || status == 'Cancelled';
  bool get isCancelled => status == 'Cancelled';

  /// The one status this order can move forward to, if any.
  String? get nextStatus => const {
    'Draft': 'Started',
    'Started': 'Completed',
    'Completed': 'Delivered',
  }[status];

  /// [today] is `yyyy-MM-dd`.
  bool isOverdue(String today) =>
      !isClosed && expectedDelivery.compareTo(today) < 0;
}

class OrderMeasurement {
  const OrderMeasurement({
    required this.pointId,
    required this.pointName,
    required this.length,
  });

  final int pointId;
  final String pointName;

  /// Inches.
  final double length;
}

class OrderMaterial {
  const OrderMaterial({
    required this.itemId,
    required this.uomId,
    required this.quantity,
  });

  final int itemId;
  final int uomId;
  final double quantity;
}

/// One advance from the customer or one payment to the tailor.
class MoneyRecord {
  const MoneyRecord({
    required this.voucherNo,
    required this.date,
    required this.amount,
    required this.isCancelled,
  });

  final String voucherNo;
  final String date;
  final double amount;
  final bool isCancelled;
}

class MeasurementSource {
  const MeasurementSource({
    required this.measuredOn,
    required this.notes,
    required this.style,
    required this.services,
  });

  final String measuredOn;
  final String notes;

  /// Style group id to option id.
  final Map<String, String> style;

  /// Stitching service names.
  final List<String> services;
}

/// A customer's latest saved measurement.
class SavedMeasurement {
  const SavedMeasurement({required this.id, required this.micrometres});

  final String id;

  /// Keyed by field label, trimmed and lower case.
  final Map<String, int> micrometres;
}

class NamedOption {
  const NamedOption(this.id, this.name);

  final int id;
  final String name;
}

class LedgerOption extends NamedOption {
  const LedgerOption(
    super.id,
    super.name, {
    this.contactId,
    this.isCashOrBank = false,
  });

  final int? contactId;
  final bool isCashOrBank;
}

/// The lists the work order screens choose from and take names from.
class WorkOrderLookups {
  const WorkOrderLookups({
    required this.branches,
    required this.customers,
    required this.tailors,
    required this.items,
    required this.uoms,
    required this.ledgers,
  });

  final List<NamedOption> branches;
  final List<NamedOption> customers;
  final List<NamedOption> tailors;
  final List<NamedOption> items;
  final List<NamedOption> uoms;
  final List<LedgerOption> ledgers;

  static String nameOf(List<NamedOption> options, int id) {
    for (final option in options) {
      if (option.id == id) return option.name;
    }
    return '#$id';
  }

  List<LedgerOption> ledgersOf(int? contactId) => [
    for (final ledger in ledgers)
      if (contactId != null && ledger.contactId == contactId) ledger,
  ];

  List<LedgerOption> get cashAndBank => [
    for (final ledger in ledgers)
      if (ledger.isCashOrBank) ledger,
  ];
}

/// What the order form collects. Sent to create or to edit an order.
class WorkOrderDraft {
  const WorkOrderDraft({
    required this.branchId,
    required this.customerContactId,
    required this.customerLedgerId,
    required this.tailorContactId,
    required this.tailorLedgerId,
    required this.customerPrice,
    required this.stitchingRate,
    required this.expectedDelivery,
    required this.finishedItemId,
    required this.measurements,
    required this.materials,
    this.customerMeasurementId,
  });

  final int branchId;
  final int customerContactId;
  final int customerLedgerId;
  final int tailorContactId;
  final int tailorLedgerId;
  final double customerPrice;
  final double stitchingRate;
  final String expectedDelivery;
  final int finishedItemId;

  /// Point id to length in inches.
  final Map<int, double> measurements;
  final List<OrderMaterial> materials;
  final String? customerMeasurementId;
}

class MoneyEntry {
  const MoneyEntry({
    required this.amount,
    required this.date,
    required this.voucherNo,
    required this.cashLedgerId,
  });

  final double amount;
  final String date;
  final String voucherNo;
  final int cashLedgerId;
}

/// A refusal or failure with a message fit to show the user.
class WorkOrderException implements Exception {
  const WorkOrderException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Every method throws [WorkOrderException] when it fails.
abstract interface class WorkOrderRepository {
  Future<List<WorkOrder>> list();
  Future<WorkOrder> get(int id);
  Future<WorkOrderLookups> lookups();

  /// The measurement points of an item, in order.
  Future<List<NamedOption>> measurementPoints(int itemId);
  Future<SavedMeasurement?> latestMeasurement(int customerContactId);
  Future<void> create(WorkOrderDraft draft);
  Future<void> update(int id, WorkOrderDraft draft);
  Future<void> changeStatus(int id, String status);
  Future<void> addAdvance(int id, MoneyEntry entry);
  Future<void> addTailorPayment(int id, MoneyEntry entry);
}
