import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/entities/schedule.dart';
import 'package:cat_feeder/features/feeder/domain/repositories/feeder_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchSchedules implements StreamUseCase<List<Schedule>, NoParams> {
  final FeederRepository _repo;
  WatchSchedules(this._repo);
  @override
  Stream<List<Schedule>> call(NoParams params) => _repo.watchSchedules();
}
