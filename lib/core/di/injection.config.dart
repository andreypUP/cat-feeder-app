// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:cat_feeder/core/config/app_config.dart' as _i899;
import 'package:cat_feeder/core/di/register_module.dart' as _i263;
import 'package:cat_feeder/core/storage/secure_storage.dart' as _i673;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:firebase_database/firebase_database.dart' as _i345;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i59.FirebaseAuth>(() => registerModule.firebaseAuth);
    gh.lazySingleton<_i345.FirebaseDatabase>(
      () => registerModule.database(gh<_i899.AppConfig>()),
    );
    gh.lazySingleton<_i673.SecureStorage>(
      () => _i673.SecureStorage(gh<_i558.FlutterSecureStorage>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i263.RegisterModule {}
