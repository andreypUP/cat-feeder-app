import 'package:cat_feeder/features/feeder/data/datasources/fake_feeder_data_source.dart';
import 'package:cat_feeder/features/feeder/data/models/schedule_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('addSchedule emits an updated list on the stream', () async {
    final ds = FakeFeederDataSource();
    final future = ds.watchSchedules().firstWhere((list) => list.isNotEmpty);

    await ds.addSchedule(const ScheduleModel(
      id: 's1',
      time: '2026-05-31 08:00',
      isEnabled: true,
      label: 'Morning',
      createdAt: '2026-05-30 22:00',
    ));

    final list = await future;
    expect(list.single.label, 'Morning');
  });

  test('toggleSchedule flips isEnabled', () async {
    final ds = FakeFeederDataSource();
    await ds.addSchedule(const ScheduleModel(
      id: 's1', time: '08:00', isEnabled: true, label: 'M', createdAt: ''));
    await ds.toggleSchedule('s1', false);
    final list = await ds.watchSchedules().first;
    expect(list.single.isEnabled, false);
  });
}
