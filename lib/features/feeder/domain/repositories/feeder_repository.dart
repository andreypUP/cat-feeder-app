import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/features/feeder/domain/entities/feed_event.dart';
import 'package:cat_feeder/features/feeder/domain/entities/schedule.dart';

abstract class FeederRepository {
  Stream<List<Schedule>> watchSchedules();
  Stream<List<FeedEvent>> watchHistory();
  Future<Result<void>> feedNow();
  Future<Result<void>> addSchedule(Schedule schedule);
  Future<Result<void>> toggleSchedule(String id, bool isEnabled);
  Future<Result<void>> deleteSchedule(String id);
}
