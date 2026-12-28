import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/home_shell.dart';
import '../../../reports/presentation/bloc/dashboard_bloc.dart';
import '../../../reports/presentation/bloc/dashboard_event.dart';
import '../../../contacts/domain/repositories/contact_repository.dart';
import '../../../inventory/domain/repositories/inventory_repository.dart';
import '../../../purchases/domain/repositories/purchase_repository.dart';
import '../../../sales/domain/repositories/sales_repository.dart';
import '../../../tailoring/data/api_work_order_repository.dart';

/// Main dashboard page that wraps the home shell with required blocs
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DashboardBloc(
        context.read<SalesRepository>(),
        context.read<ContactRepository>(),
        context.read<PurchaseRepository>(),
        ApiWorkOrderRepository(context.read<Dio>()),
        context.read<InventoryRepository>(),
      )..add(DashboardStarted()),
      child: const HomeShell(),
    );
  }
}
