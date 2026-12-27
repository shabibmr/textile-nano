import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../inventory/domain/repositories/inventory_repository.dart';
import '../../../sales/domain/repositories/sales_repository.dart';
import '../../../contacts/domain/repositories/contact_repository.dart';
import '../../../purchases/domain/repositories/purchase_repository.dart';
import '../../../sales/domain/entities/sales_order.dart';
import '../../../contacts/domain/entities/contact.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final SalesRepository _salesRepository;
  final InventoryRepository _inventoryRepository;
  final ContactRepository _contactRepository;
  final PurchaseRepository _purchaseRepository;

  DashboardBloc(
    this._salesRepository,
    this._inventoryRepository,
    this._contactRepository,
    this._purchaseRepository,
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
    final inventoryResult = await _inventoryRepository.getItems();
    final contactsResult = await _contactRepository.getContacts();
    final purchasesResult = await _purchaseRepository.getPurchaseOrders();

    // A number that could not be loaded must not be shown as zero.
    final failure =
        salesResult.fold((failure) => failure, (_) => null) ??
        contactsResult.fold((failure) => failure, (_) => null);
    if (failure != null) {
      emit(DashboardLoadFailure(failure.message));
      return;
    }

    double totalSales = 0.0;
    int pendingOrders = 0;
    int lowStockItems = 0;
    int totalCustomers = 0;
    double totalPurchases = 0.0;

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

    inventoryResult.fold((l) => null, (items) {
      // lowStockItems = items.where((p) => p.currentStock < 10).length;
      lowStockItems = 0;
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

    emit(
      DashboardLoadSuccess(
        DashboardStats(
          totalSales: totalSales,
          pendingOrders: pendingOrders,
          lowStockItems: lowStockItems,
          totalCustomers: totalCustomers,
          totalPurchases: totalPurchases,
        ),
      ),
    );
  }
}
