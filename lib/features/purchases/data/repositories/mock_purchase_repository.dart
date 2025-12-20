import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failures.dart';
import '../../../contacts/domain/entities/contact.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/repositories/purchase_repository.dart';

class MockPurchaseRepository implements PurchaseRepository {
  final List<PurchaseOrder> _orders = [
    PurchaseOrder(
      id: '1',
      poNumber: 'PO-001',
      orderDate: DateTime.now(),
      supplier: const Contact(
        id: '2',
        name: 'Jane Smith',
        type: ContactType.supplier,
      ),
      items: const [],
      status: PurchaseOrderStatus.received,
    ),
  ];

  @override
  Future<Either<Failure, List<PurchaseOrder>>> getPurchaseOrders() async {
    await Future.delayed(const Duration(seconds: 1));
    return Right(_orders);
  }

  @override
  Future<Either<Failure, PurchaseOrder>> createPurchaseOrder(
    PurchaseOrder order,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    final newOrder = PurchaseOrder(
      id: const Uuid().v4(),
      poNumber: order.poNumber,
      supplier: order.supplier,
      orderDate: order.orderDate,
      items: order.items,
      status: order.status,
      taxTotal: order.taxTotal,
      remarks: order.remarks,
    );
    _orders.add(newOrder);
    return Right(newOrder);
  }

  @override
  Future<Either<Failure, PurchaseOrder>> updatePurchaseOrder(
    PurchaseOrder order,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _orders.indexWhere((o) => o.id == order.id);
    if (index != -1) {
      _orders[index] = order;
      return Right(order);
    }
    return Left(ServerFailure('Order not found'));
  }

  @override
  Future<Either<Failure, void>> deletePurchaseOrder(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _orders.removeWhere((o) => o.id == id);
    return const Right(null);
  }
}
