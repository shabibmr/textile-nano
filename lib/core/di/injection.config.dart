// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:google_sign_in/google_sign_in.dart' as _i116;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../features/auth/data/datasources/auth_remote_data_source.dart'
    as _i107;
import '../../features/auth/data/repositories/auth_repository_impl.dart'
    as _i153;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i787;
import '../../features/auth/domain/usecases/select_tenant.dart' as _i434;
import '../../features/auth/domain/usecases/sign_in_with_email_password.dart'
    as _i466;
import '../../features/auth/domain/usecases/sign_in_with_google.dart' as _i692;
import '../../features/auth/domain/usecases/sign_out.dart' as _i568;
import '../../features/auth/presentation/bloc/auth_bloc.dart' as _i797;
import '../../features/contacts/data/datasources/contact_remote_data_source.dart'
    as _i971;
import '../../features/contacts/data/repositories/contact_repository_impl.dart'
    as _i929;
import '../../features/contacts/domain/repositories/contact_repository.dart'
    as _i873;
import '../../features/contacts/domain/usecases/contact_usecases.dart' as _i96;
import '../../features/contacts/presentation/bloc/contact_bloc.dart' as _i573;
import '../../features/inventory/data/datasources/inventory_remote_data_source.dart'
    as _i248;
import '../../features/inventory/data/repositories/inventory_repository_impl.dart'
    as _i572;
import '../../features/inventory/domain/repositories/inventory_repository.dart'
    as _i422;
import '../../features/inventory/domain/usecases/product_usecases.dart'
    as _i607;
import '../../features/inventory/domain/usecases/uom_usecases.dart' as _i692;
import '../../features/inventory/presentation/bloc/inventory_bloc.dart'
    as _i690;
import '../network/dio_client.dart' as _i667;
import 'injection.dart' as _i464;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.prefs,
      preResolve: true,
    );
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.lazySingleton<_i59.FirebaseAuth>(() => registerModule.firebaseAuth);
    gh.lazySingleton<_i116.GoogleSignIn>(() => registerModule.googleSignIn);
    gh.singleton<_i667.DioClient>(() => _i667.DioClient(gh<_i361.Dio>()));
    gh.singleton<_i971.ContactRemoteDataSource>(
      () => _i971.ContactRemoteDataSource(gh<_i361.Dio>()),
    );
    gh.singleton<_i248.InventoryRemoteDataSource>(
      () => _i248.InventoryRemoteDataSource(gh<_i361.Dio>()),
    );
    gh.singleton<_i422.InventoryRepository>(
      () =>
          _i572.InventoryRepositoryImpl(gh<_i248.InventoryRemoteDataSource>()),
    );
    gh.singleton<_i107.AuthRemoteDataSource>(
      () => _i107.AuthRemoteDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i116.GoogleSignIn>(),
      ),
    );
    gh.singleton<_i873.ContactRepository>(
      () => _i929.ContactRepositoryImpl(gh<_i971.ContactRemoteDataSource>()),
    );
    gh.lazySingleton<_i607.GetProducts>(
      () => _i607.GetProducts(gh<_i422.InventoryRepository>()),
    );
    gh.lazySingleton<_i607.CreateProduct>(
      () => _i607.CreateProduct(gh<_i422.InventoryRepository>()),
    );
    gh.lazySingleton<_i607.UpdateProduct>(
      () => _i607.UpdateProduct(gh<_i422.InventoryRepository>()),
    );
    gh.lazySingleton<_i607.DeleteProduct>(
      () => _i607.DeleteProduct(gh<_i422.InventoryRepository>()),
    );
    gh.lazySingleton<_i692.GetUoms>(
      () => _i692.GetUoms(gh<_i422.InventoryRepository>()),
    );
    gh.lazySingleton<_i692.CreateUom>(
      () => _i692.CreateUom(gh<_i422.InventoryRepository>()),
    );
    gh.lazySingleton<_i692.UpdateUom>(
      () => _i692.UpdateUom(gh<_i422.InventoryRepository>()),
    );
    gh.lazySingleton<_i692.DeleteUom>(
      () => _i692.DeleteUom(gh<_i422.InventoryRepository>()),
    );
    gh.singleton<_i787.AuthRepository>(
      () => _i153.AuthRepositoryImpl(
        remoteDataSource: gh<_i107.AuthRemoteDataSource>(),
        sharedPreferences: gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i96.GetContacts>(
      () => _i96.GetContacts(gh<_i873.ContactRepository>()),
    );
    gh.lazySingleton<_i96.CreateContact>(
      () => _i96.CreateContact(gh<_i873.ContactRepository>()),
    );
    gh.lazySingleton<_i96.UpdateContact>(
      () => _i96.UpdateContact(gh<_i873.ContactRepository>()),
    );
    gh.lazySingleton<_i96.DeleteContact>(
      () => _i96.DeleteContact(gh<_i873.ContactRepository>()),
    );
    gh.factory<_i573.ContactBloc>(
      () => _i573.ContactBloc(
        getContacts: gh<_i96.GetContacts>(),
        createContact: gh<_i96.CreateContact>(),
        updateContact: gh<_i96.UpdateContact>(),
        deleteContact: gh<_i96.DeleteContact>(),
      ),
    );
    gh.factory<_i690.InventoryBloc>(
      () => _i690.InventoryBloc(
        getProducts: gh<_i607.GetProducts>(),
        getUoms: gh<_i692.GetUoms>(),
        createProduct: gh<_i607.CreateProduct>(),
        updateProduct: gh<_i607.UpdateProduct>(),
        deleteProduct: gh<_i607.DeleteProduct>(),
        createUom: gh<_i692.CreateUom>(),
        updateUom: gh<_i692.UpdateUom>(),
        deleteUom: gh<_i692.DeleteUom>(),
      ),
    );
    gh.factory<_i434.SelectTenant>(
      () => _i434.SelectTenant(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i466.SignInWithEmailPassword>(
      () => _i466.SignInWithEmailPassword(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i692.SignInWithGoogle>(
      () => _i692.SignInWithGoogle(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i568.SignOut>(() => _i568.SignOut(gh<_i787.AuthRepository>()));
    gh.factory<_i797.AuthBloc>(
      () => _i797.AuthBloc(
        signInWithEmailPassword: gh<_i466.SignInWithEmailPassword>(),
        signInWithGoogle: gh<_i692.SignInWithGoogle>(),
        signOut: gh<_i568.SignOut>(),
        selectTenant: gh<_i434.SelectTenant>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i464.RegisterModule {}
