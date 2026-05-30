import 'package:cat_feeder/features/feeder/data/models/schedule_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromRtdb parses a schedule entry', () {
    final model = ScheduleModel.fromRtdb('schedule_1', {
      'time': '2026-05-31 08:00',
      'isEnabled': true,
      'label': 'Morning Feed',
      'created_at': '2026-05-30 22:00',
    });
    expect(model.id, 'schedule_1');
    expect(model.time, '2026-05-31 08:00');
    expect(model.isEnabled, true);
    expect(model.label, 'Morning Feed');
  });

  test('toRtdb omits the id and round-trips fields', () {
    final model = ScheduleModel.fromRtdb('s1', {
      'time': '2026-05-31 08:00',
      'isEnabled': false,
      'label': 'X',
      'created_at': '2026-05-30 22:00',
    });
    final map = model.toRtdb();
    expect(map.containsKey('id'), false);
    expect(map['isEnabled'], false);
    expect(map['label'], 'X');
  });
}
