import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/repositories/feeder_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class FeedNow implements UseCase<void, NoParams> {
  final FeederRepository _repo;
  FeedNow(this._repo);
  @override
  Future<Result<void>> call(NoParams params) => _repo.feedNow();
}
