import 'package:cat_feeder/features/feeder/data/models/feed_event_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromRtdb parses a history entry with nullable label', () {
    final model = FeedEventModel.fromRtdb('e1', {
      'timestamp': '2026-05-31 08:00',
      'action': 'Manual Feed',
      'status': 'Success',
    });
    expect(model.id, 'e1');
    expect(model.action, 'Manual Feed');
    expect(model.label, isNull);
  });
}
