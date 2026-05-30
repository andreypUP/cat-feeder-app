import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/auth/domain/entities/app_user.dart';
import 'package:cat_feeder/features/auth/domain/repositories/auth_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchAuthState implements StreamUseCase<AppUser?, NoParams> {
  final AuthRepository _repo;
  WatchAuthState(this._repo);

  @override
  Stream<AppUser?> call(NoParams params) => _repo.watchAuthState();
}
