import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/repositories/feeder_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class DeleteSchedule implements UseCase<void, String> {
  final FeederRepository _repo;
  DeleteSchedule(this._repo);
  @override
  Future<Result<void>> call(String id) => _repo.deleteSchedule(id);
}
