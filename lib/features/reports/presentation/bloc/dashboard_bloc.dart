import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../sales/domain/repositories/sales_repository.dart';
import '../../../contacts/domain/repositories/contact_repository.dart';
import '../../../inventory/domain/repositories/inventory_repository.dart';
import '../../../purchases/domain/repositories/purchase_repository.dart';
import '../../../sales/domain/entities/sales_order.dart';
import '../../../contacts/domain/entities/contact.dart';
import '../../../tailoring/domain/work_order.dart';
import '../../../tailoring/presentation/work_order_widgets.dart' show isoDay;
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final SalesRepository _salesRepository;
  final ContactRepository _contactRepository;
  final PurchaseRepository _purchaseRepository;
  final WorkOrderRepository _workOrderRepository;
  final InventoryRepository _inventoryRepository;

  DashboardBloc(
    this._salesRepository,
    this._contactRepository,
    this._purchaseRepository,
    this._workOrderRepository,
    this._inventoryRepository,
  ) : super(DashboardInitial()) {
    on<DashboardStarted>(_onStarted);
    on<DashboardRefreshRequested>(_onStarted);
  }

  Future<void> _onStarted(
    DashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    // A refresh keeps the current numbers on screen until the new ones arrive.
    if (state is! DashboardLoadSuccess) emit(DashboardLoadInProgress());

    final salesResult = await _salesRepository.getSalesOrders();
    final contactsResult = await _contactRepository.getContacts();
    final purchasesResult = await _purchaseRepository.getPurchaseOrders();
    final itemsResult = await _inventoryRepository.getItems();

    // A number that could not be loaded must not be shown as zero.
    final failure =
        salesResult.fold((failure) => failure, (_) => null) ??
        contactsResult.fold((failure) => failure, (_) => null) ??
        itemsResult.fold((failure) => failure, (_) => null);
    if (failure != null) {
      emit(DashboardLoadFailure(failure.message));
      return;
    }

    final int overdueWorkOrders;
    try {
      final today = isoDay(DateTime.now());
      overdueWorkOrders = (await _workOrderRepository.list())
          .where((order) => order.isOverdue(today))
          .length;
    } on WorkOrderException catch (error) {
      emit(DashboardLoadFailure(error.message));
      return;
    }

    double totalSales = 0.0;
    int pendingOrders = 0;
    int totalCustomers = 0;
    double totalPurchases = 0.0;
    int lowStockItems = 0;

    salesResult.fold((l) => null, (orders) {
      for (var order in orders) {
        if (order.status != SalesOrderStatus.cancelled) {
          totalSales += order.totalAmount;
        }
        if (order.status == SalesOrderStatus.pending) {
          pendingOrders++;
        }
      }
    });

    contactsResult.fold((l) => null, (contacts) {
      totalCustomers = contacts
          .where((c) => c.type == ContactType.customer)
          .length;
    });

    purchasesResult.fold((l) => null, (orders) {
      for (var order in orders) {
        totalPurchases += order.totalAmount;
      }
    });

    itemsResult.fold((l) => null, (items) {
      lowStockItems = items.where((item) => item.isLowStock).length;
    });

    emit(
      DashboardLoadSuccess(
        DashboardStats(
          totalSales: totalSales,
          pendingOrders: pendingOrders,
          overdueWorkOrders: overdueWorkOrders,
          lowStockItems: lowStockItems,
          totalCustomers: totalCustomers,
          totalPurchases: totalPurchases,
        ),
      ),
    );
  }
}
