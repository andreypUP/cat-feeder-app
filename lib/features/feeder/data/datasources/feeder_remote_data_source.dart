import 'package:cat_feeder/features/feeder/data/models/feed_event_model.dart';
import 'package:cat_feeder/features/feeder/data/models/schedule_model.dart';

abstract class FeederRemoteDataSource {
  Stream<List<ScheduleModel>> watchSchedules();
  Stream<List<FeedEventModel>> watchHistory();
  Future<void> feedNow();
  Future<void> addSchedule(ScheduleModel schedule);
  Future<void> toggleSchedule(String id, bool isEnabled);
  Future<void> deleteSchedule(String id);
}
