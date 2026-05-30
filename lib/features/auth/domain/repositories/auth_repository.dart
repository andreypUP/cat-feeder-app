import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/features/auth/domain/entities/app_user.dart';

abstract class AuthRepository {
  Stream<AppUser?> watchAuthState();
  Future<Result<AppUser>> signIn(String email, String password);
  Future<Result<AppUser>> signUp(String email, String password);
  Future<Result<void>> signOut();
}
