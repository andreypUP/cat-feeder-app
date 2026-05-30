import 'package:cat_feeder/core/config/flavor.dart';

class AppConfig {
  final Flavor flavor;
  final String dataSource; // 'firebase' | 'fake'
  final String firebaseDbUrl;
  final String logLevel;

  const AppConfig({
    required this.flavor,
    required this.dataSource,
    required this.firebaseDbUrl,
    required this.logLevel,
  });

  factory AppConfig.fromMap(Map<String, String> env) {
    return AppConfig(
      flavor: Flavor.fromString(env['APP_ENV']),
      dataSource: env['DATA_SOURCE'] ?? 'firebase',
      firebaseDbUrl: env['FIREBASE_DB_URL'] ?? '',
      logLevel: env['LOG_LEVEL'] ?? 'debug',
    );
  }
}
