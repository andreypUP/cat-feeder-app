import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/auth/domain/repositories/auth_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class SignOut implements UseCase<void, NoParams> {
  final AuthRepository _repo;
  SignOut(this._repo);

  @override
  Future<Result<void>> call(NoParams params) => _repo.signOut();
}
