import 'package:cat_feeder/core/config/app_config.dart';
import 'package:cat_feeder/core/di/injection.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

final GetIt sl = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies(AppConfig config) async {
  // AppConfig comes from runtime .env, so register before generated init.
  sl.registerSingleton<AppConfig>(config);
  sl.init(environment: config.dataSource);
}
