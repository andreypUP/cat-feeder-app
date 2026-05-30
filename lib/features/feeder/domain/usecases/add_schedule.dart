import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/entities/schedule.dart';
import 'package:cat_feeder/features/feeder/domain/repositories/feeder_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class AddSchedule implements UseCase<void, Schedule> {
  final FeederRepository _repo;
  AddSchedule(this._repo);
  @override
  Future<Result<void>> call(Schedule params) => _repo.addSchedule(params);
}
