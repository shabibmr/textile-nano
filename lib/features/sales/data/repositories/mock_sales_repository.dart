import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failures.dart';
import '../../../contacts/domain/entities/contact.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/repositories/sales_repository.dart';

class MockSalesRepository implements SalesRepository {
  final List<SalesOrder> _orders = [
    SalesOrder(
      id: '1',
      orderNumber: 'SO-001',
      orderDate: DateTime.now(),
      customer: const Contact(
        id: '1',
        name: 'John Doe',
        type: ContactType.customer,
      ),
      items: const [],
      status: SalesOrderStatus.pending,
    ),
    SalesOrder(
      id: '2',
      orderNumber: 'SO-002',
      orderDate: DateTime.now().subtract(const Duration(days: 1)),
      customer: const Contact(
        id: '2',
        name: 'Jane Smith',
        type: ContactType.customer,
      ),
      items: const [],
      status: SalesOrderStatus.completed,
    ),
  ];

  @override
  Future<Either<Failure, List<SalesOrder>>> getSalesOrders() async {
    await Future.delayed(const Duration(seconds: 1));
    return Right(_orders);
  }

  @override
  Future<Either<Failure, SalesOrder>> getSalesOrder(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final order = _orders.firstWhere((o) => o.id == id);
      return Right(order);
    } catch (e) {
      return Left(ServerFailure('Order not found'));
    }
  }

  @override
  Future<Either<Failure, SalesOrder>> createSalesOrder(SalesOrder order) async {
    await Future.delayed(const Duration(seconds: 1));
    final newOrder = SalesOrder(
      id: const Uuid().v4(),
      orderNumber: order.orderNumber,
      orderDate: order.orderDate,
      customer: order.customer,
      items: order.items,
      status: order.status,
      remarks: order.remarks,
      discountTotal: order.discountTotal,
      taxTotal: order.taxTotal,
    );
    _orders.add(newOrder);
    return Right(newOrder);
  }

  @override
  Future<Either<Failure, SalesOrder>> updateSalesOrder(SalesOrder order) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _orders.indexWhere((o) => o.id == order.id);
    if (index != -1) {
      _orders[index] = order;
      return Right(order);
    }
    return Left(ServerFailure('Order not found'));
  }

  @override
  Future<Either<Failure, void>> deleteSalesOrder(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _orders.removeWhere((o) => o.id == id);
    return const Right(null);
  }
}
