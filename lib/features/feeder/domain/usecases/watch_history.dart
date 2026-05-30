import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/feeder/domain/entities/feed_event.dart';
import 'package:cat_feeder/features/feeder/domain/repositories/feeder_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchHistory implements StreamUseCase<List<FeedEvent>, NoParams> {
  final FeederRepository _repo;
  WatchHistory(this._repo);
  @override
  Stream<List<FeedEvent>> call(NoParams params) => _repo.watchHistory();
}
