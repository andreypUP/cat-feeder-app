import 'package:cat_feeder/core/error/exceptions.dart';
import 'package:cat_feeder/features/feeder/data/datasources/feeder_remote_data_source.dart';
import 'package:cat_feeder/features/feeder/data/models/feed_event_model.dart';
import 'package:cat_feeder/features/feeder/data/models/schedule_model.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: FeederRemoteDataSource, env: ['firebase'])
class FirebaseFeederDataSource implements FeederRemoteDataSource {
  final FirebaseDatabase _db;
  FirebaseFeederDataSource(this._db);

  DatabaseReference get _root => _db.ref('cat_feeder');

  @override
  Stream<List<ScheduleModel>> watchSchedules() {
    return _root.child('schedules').onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) return <ScheduleModel>[];
      final map = Map<dynamic, dynamic>.from(value as Map);
      return map.entries
          .map((e) => ScheduleModel.fromRtdb(
              e.key as String, Map<dynamic, dynamic>.from(e.value as Map)))
          .toList();
    });
  }

  @override
  Stream<List<FeedEventModel>> watchHistory() {
    return _root.child('history').onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) return <FeedEventModel>[];
      final map = Map<dynamic, dynamic>.from(value as Map);
      return map.entries
          .map((e) => FeedEventModel.fromRtdb(
              e.key as String, Map<dynamic, dynamic>.from(e.value as Map)))
          .toList();
    });
  }

  @override
  Future<void> feedNow() async {
    try {
      await _root.child('feeder_control/feed_now').set(true);
      await Future.delayed(const Duration(milliseconds: 500));
      await _root.child('feeder_control/feed_now').set(false);
    } catch (e) {
      throw ServerException('Failed to trigger feed: $e');
    }
  }

  @override
  Future<void> addSchedule(ScheduleModel schedule) async {
    try {
      await _root.child('schedules/${schedule.id}').set(schedule.toRtdb());
    } catch (e) {
      throw ServerException('Failed to add schedule: $e');
    }
  }

  @override
  Future<void> toggleSchedule(String id, bool isEnabled) async {
    try {
      await _root.child('schedules/$id/isEnabled').set(isEnabled);
    } catch (e) {
      throw ServerException('Failed to toggle schedule: $e');
    }
  }

  @override
  Future<void> deleteSchedule(String id) async {
    try {
      await _root.child('schedules/$id').remove();
    } catch (e) {
      throw ServerException('Failed to delete schedule: $e');
    }
  }
}
