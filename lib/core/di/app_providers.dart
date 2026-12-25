import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/constants.dart';
import '../network/dio_client.dart';
import '../../features/accounts/data/repositories/api_account_repository.dart';
import '../../features/accounts/domain/repositories/account_repository.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/select_tenant.dart';
import '../../features/auth/domain/usecases/sign_in_with_apple.dart';
import '../../features/auth/domain/usecases/sign_in_with_email_password.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/contacts/data/repositories/api_contacts_repository.dart';
import '../../features/contacts/domain/repositories/contact_repository.dart';
import '../../features/inventory/data/repositories/api_inventory_repository.dart';
import '../../features/inventory/domain/repositories/inventory_repository.dart';
import '../../features/purchases/data/repositories/api_purchase_repository.dart';
import '../../features/purchases/domain/repositories/purchase_repository.dart';
import '../../features/sales/data/repositories/api_sales_repository.dart';
import '../../features/sales/domain/repositories/sales_repository.dart';
import '../../features/users/data/datasources/user_group_remote_data_source.dart';
import '../../features/users/data/repositories/user_group_repository_impl.dart';
import '../../features/users/domain/repositories/user_group_repository.dart';
import '../../features/hr/data/datasources/department_remote_data_source.dart';
import '../../features/hr/data/repositories/department_repository_impl.dart';
import '../../features/hr/domain/repositories/department_repository.dart';
import '../../features/hr/data/datasources/designation_remote_data_source.dart';
import '../../features/hr/data/repositories/designation_repository_impl.dart';
import '../../features/hr/domain/repositories/designation_repository.dart';
import '../services/tenant_provider.dart';

class AppProviders extends StatelessWidget {
  final Widget child;
  final SharedPreferences sharedPreferences;

  const AppProviders({
    super.key,
    required this.child,
    required this.sharedPreferences,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Independent Services / Singletons
    final tenantProvider = TenantProvider();
    final dioClient = DioClient(Dio(), tenantProvider);
    final savedToken = sharedPreferences.getString(AppConstants.keyAccessToken);
    if (savedToken != null && savedToken.isNotEmpty) {
      dioClient.setAuthToken(savedToken);
    }
    final dio = dioClient.dio;
    final firebaseAuth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    final googleSignIn = GoogleSignIn();

    // 2. Data Sources & Repositories
    // Note: We create them here. If they need disposal, use a robust DI or StatefulWidget.
    // For pure Dart classes without listeners, this is fine.

    final authRemoteDataSource = AuthRemoteDataSource(
      dio,
      // googleSignIn,
      // firebaseAuth,
    );

    final authRepository = AuthRepositoryImpl(
      authRemoteDataSource,
      sharedPreferences,
      tenantProvider,
    );

    final salesRepository = ApiSalesRepository(dio);
    final inventoryRepository = ApiInventoryRepository(dio);
    final contactRepository = ApiContactsRepository(dio);
    final accountRepository = ApiAccountRepository(dio);
    final purchaseRepository = ApiPurchaseRepository(dio);

    final userGroupRemoteDataSource = UserGroupRemoteDataSourceImpl(
      client: dio,
    );
    final userGroupRepository = UserGroupRepositoryImpl(
      remoteDataSource: userGroupRemoteDataSource,
    );

    final departmentRemoteDataSource = DepartmentRemoteDataSourceImpl(
      client: dio,
    );
    final departmentRepository = DepartmentRepositoryImpl(
      remoteDataSource: departmentRemoteDataSource,
    );

    final designationRemoteDataSource = DesignationRemoteDataSourceImpl(
      client: dio,
    );
    final designationRepository = DesignationRepositoryImpl(
      remoteDataSource: designationRemoteDataSource,
    );

    return MultiRepositoryProvider(
      providers: [
        // Services
        RepositoryProvider<SharedPreferences>.value(value: sharedPreferences),
        RepositoryProvider<Dio>.value(value: dio),
        RepositoryProvider<FirebaseAuth>.value(value: firebaseAuth),
        RepositoryProvider<FirebaseFirestore>.value(value: firestore),
        RepositoryProvider<GoogleSignIn>.value(value: googleSignIn),
        RepositoryProvider<TenantProvider>.value(value: tenantProvider),

        // Repositories
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<SalesRepository>.value(value: salesRepository),
        RepositoryProvider<InventoryRepository>.value(
          value: inventoryRepository,
        ),
        RepositoryProvider<ContactRepository>.value(value: contactRepository),
        RepositoryProvider<AccountRepository>.value(value: accountRepository),
        RepositoryProvider<PurchaseRepository>.value(value: purchaseRepository),
        RepositoryProvider<UserGroupRepository>.value(
          value: userGroupRepository,
        ),
        RepositoryProvider<DepartmentRepository>.value(
          value: departmentRepository,
        ),
        RepositoryProvider<DesignationRepository>.value(
          value: designationRepository,
        ),
      ],
      child: BlocProvider(
        create: (context) => AuthBloc(
          signInWithEmailPassword: SignInWithEmailPassword(authRepository),
          signInWithGoogle: SignInWithGoogle(authRepository),
          signInWithApple: SignInWithApple(authRepository),
          signOut: SignOut(authRepository),
          selectTenant: SelectTenant(authRepository),
          getCurrentUser: GetCurrentUser(authRepository),
        )..add(const AuthCheckRequested()),
        child: child,
      ),
    );
  }
}
