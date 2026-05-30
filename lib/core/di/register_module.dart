import 'package:cat_feeder/core/config/app_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Registers third-party singletons that injectable can't construct directly.
@module
abstract class RegisterModule {
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @lazySingleton
  FirebaseAuth get firebaseAuth => FirebaseAuth.instance;

  // AppConfig is registered manually in configureDependencies (needs runtime env).
  @lazySingleton
  FirebaseDatabase database(AppConfig config) {
    final db = FirebaseDatabase.instance;
    if (config.firebaseDbUrl.isNotEmpty) {
      db.databaseURL = config.firebaseDbUrl;
    }
    return db;
  }
}
