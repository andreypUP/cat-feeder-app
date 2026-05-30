import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/auth/domain/entities/app_user.dart';
import 'package:cat_feeder/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class AuthParams extends Equatable {
  final String email;
  final String password;
  const AuthParams(this.email, this.password);
  @override
  List<Object?> get props => [email, password];
}

@injectable
class SignIn implements UseCase<AppUser, AuthParams> {
  final AuthRepository _repo;
  SignIn(this._repo);

  @override
  Future<Result<AppUser>> call(AuthParams params) =>
      _repo.signIn(params.email, params.password);
}
