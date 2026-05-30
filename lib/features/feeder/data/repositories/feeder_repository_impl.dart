import 'package:cat_feeder/core/error/exceptions.dart';
import 'package:cat_feeder/core/error/failures.dart';
import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/features/feeder/data/datasources/feeder_remote_data_source.dart';
import 'package:cat_feeder/features/feeder/data/models/schedule_model.dart';
import 'package:cat_feeder/features/feeder/domain/entities/feed_event.dart';
import 'package:cat_feeder/features/feeder/domain/entities/schedule.dart';
import 'package:cat_feeder/features/feeder/domain/repositories/feeder_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: FeederRepository)
class FeederRepositoryImpl implements FeederRepository {
  final FeederRemoteDataSource _ds;
  FeederRepositoryImpl(this._ds);

  @override
  Stream<List<Schedule>> watchSchedules() => _ds.watchSchedules();

  @override
  Stream<List<FeedEvent>> watchHistory() => _ds.watchHistory();

  @override
  Future<Result<void>> feedNow() => _guard(_ds.feedNow);

  @override
  Future<Result<void>> addSchedule(Schedule schedule) => _guard(() =>
      _ds.addSchedule(ScheduleModel(
        id: schedule.id,
        time: schedule.time,
        isEnabled: schedule.isEnabled,
        label: schedule.label,
        createdAt: schedule.createdAt,
      )));

  @override
  Future<Result<void>> toggleSchedule(String id, bool isEnabled) =>
      _guard(() => _ds.toggleSchedule(id, isEnabled));

  @override
  Future<Result<void>> deleteSchedule(String id) =>
      _guard(() => _ds.deleteSchedule(id));

  Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Success(null);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }
}
