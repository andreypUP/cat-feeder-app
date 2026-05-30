import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/auth/domain/entities/app_user.dart';
import 'package:cat_feeder/features/auth/domain/repositories/auth_repository.dart';
import 'package:cat_feeder/features/auth/domain/usecases/sign_in.dart';
import 'package:injectable/injectable.dart';

@injectable
class SignUp implements UseCase<AppUser, AuthParams> {
  final AuthRepository _repo;
  SignUp(this._repo);

  @override
  Future<Result<AppUser>> call(AuthParams params) =>
      _repo.signUp(params.email, params.password);
}
