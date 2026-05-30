import 'dart:async';

import 'package:cat_feeder/features/feeder/data/datasources/feeder_remote_data_source.dart';
import 'package:cat_feeder/features/feeder/data/models/feed_event_model.dart';
import 'package:cat_feeder/features/feeder/data/models/schedule_model.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: FeederRemoteDataSource, env: ['fake'])
class FakeFeederDataSource implements FeederRemoteDataSource {
  final _schedules = <String, ScheduleModel>{};
  final _history = <FeedEventModel>[];
  final _schedulesCtrl = StreamController<List<ScheduleModel>>.broadcast();
  final _historyCtrl = StreamController<List<FeedEventModel>>.broadcast();

  void _emitSchedules() => _schedulesCtrl.add(_schedules.values.toList());
  void _emitHistory() => _historyCtrl.add(List.of(_history));

  @override
  Stream<List<ScheduleModel>> watchSchedules() async* {
    yield _schedules.values.toList();
    yield* _schedulesCtrl.stream;
  }

  @override
  Stream<List<FeedEventModel>> watchHistory() async* {
    yield List.of(_history);
    yield* _historyCtrl.stream;
  }

  @override
  Future<void> feedNow() async {
    _history.insert(
      0,
      const FeedEventModel(
        id: 'fake',
        timestamp: '2026-05-31 00:00',
        action: 'Manual Feed',
        status: 'Success',
        label: 'Feed Now',
      ),
    );
    _emitHistory();
  }

  @override
  Future<void> addSchedule(ScheduleModel schedule) async {
    _schedules[schedule.id] = schedule;
    _emitSchedules();
  }

  @override
  Future<void> toggleSchedule(String id, bool isEnabled) async {
    final s = _schedules[id];
    if (s != null) {
      _schedules[id] = ScheduleModel(
        id: s.id,
        time: s.time,
        isEnabled: isEnabled,
        label: s.label,
        createdAt: s.createdAt,
      );
      _emitSchedules();
    }
  }

  @override
  Future<void> deleteSchedule(String id) async {
    _schedules.remove(id);
    _emitSchedules();
  }
}
