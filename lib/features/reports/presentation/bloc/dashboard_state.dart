import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final double totalSales;
  final int pendingOrders;
  final int overdueWorkOrders;
  final int lowStockItems;
  final int totalCustomers;
  final double totalPurchases;

  const DashboardStats({
    required this.totalSales,
    required this.pendingOrders,
    required this.overdueWorkOrders,
    required this.lowStockItems,
    required this.totalCustomers,
    required this.totalPurchases,
  });

  factory DashboardStats.empty() => const DashboardStats(
    totalSales: 0.0,
    pendingOrders: 0,
    overdueWorkOrders: 0,
    lowStockItems: 0,
    totalCustomers: 0,
    totalPurchases: 0.0,
  );

  @override
  List<Object> get props => [
    totalSales,
    pendingOrders,
    overdueWorkOrders,
    lowStockItems,
    totalCustomers,
    totalPurchases,
  ];
}

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoadInProgress extends DashboardState {}

class DashboardLoadSuccess extends DashboardState {
  final DashboardStats stats;

  const DashboardLoadSuccess(this.stats);

  @override
  List<Object> get props => [stats];
}

class DashboardLoadFailure extends DashboardState {
  final String message;

  const DashboardLoadFailure(this.message);

  @override
  List<Object> get props => [message];
}
