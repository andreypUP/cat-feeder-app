import 'package:cat_feeder/core/config/app_config.dart';
import 'package:cat_feeder/core/config/flavor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses values from a map', () {
    final config = AppConfig.fromMap({
      'APP_ENV': 'prod',
      'DATA_SOURCE': 'fake',
      'FIREBASE_DB_URL': 'https://example.firebaseio.com',
      'LOG_LEVEL': 'warning',
    });
    expect(config.flavor, Flavor.prod);
    expect(config.dataSource, 'fake');
    expect(config.firebaseDbUrl, 'https://example.firebaseio.com');
  });

  test('defaults missing values safely', () {
    final config = AppConfig.fromMap({});
    expect(config.flavor, Flavor.dev);
    expect(config.dataSource, 'firebase');
  });
}
