import 'package:cat_feeder/core/error/exceptions.dart';
import 'package:cat_feeder/core/error/failures.dart';
import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cat_feeder/features/auth/domain/entities/app_user.dart';
import 'package:cat_feeder/features/auth/domain/repositories/auth_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _ds;
  AuthRepositoryImpl(this._ds);

  @override
  Stream<AppUser?> watchAuthState() => _ds.authStateChanges();

  @override
  Future<Result<AppUser>> signIn(String email, String password) =>
      _guard(() => _ds.signIn(email, password));

  @override
  Future<Result<AppUser>> signUp(String email, String password) =>
      _guard(() => _ds.signUp(email, password));

  @override
  Future<Result<void>> signOut() async {
    try {
      await _ds.signOut();
      return const Success(null);
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }

  Future<Result<AppUser>> _guard(Future<AppUser> Function() action) async {
    try {
      return Success(await action());
    } on AuthException catch (e) {
      return FailureResult(AuthFailure(e.message));
    } catch (e) {
      return FailureResult(UnknownFailure(e.toString()));
    }
  }
}
