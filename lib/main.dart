import 'package:cat_feeder/core/config/app_config.dart';
import 'package:cat_feeder/core/di/injection.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'firebase_options.dart';
// NOTE: app.dart is added in Phase 1. Until then, keep the old home import.
import 'legacy_home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const envFile = String.fromEnvironment('ENV_FILE', defaultValue: '.env.dev');
  await dotenv.load(fileName: envFile);
  final config = AppConfig.fromMap(dotenv.env);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await configureDependencies(config);

  runApp(const MyApp());
}
