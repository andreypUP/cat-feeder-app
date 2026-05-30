import 'package:cat_feeder/core/error/exceptions.dart';
import 'package:cat_feeder/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cat_feeder/features/auth/data/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:injectable/injectable.dart';

@LazySingleton(as: AuthRemoteDataSource)
class FirebaseAuthDataSource implements AuthRemoteDataSource {
  final fb.FirebaseAuth _auth;
  FirebaseAuthDataSource(this._auth);

  @override
  Stream<UserModel?> authStateChanges() => _auth.authStateChanges().map(
        (user) => user == null ? null : UserModel.fromFirebase(user),
      );

  @override
  Future<UserModel> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return UserModel.fromFirebase(cred.user!);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Sign-in failed');
    }
  }

  @override
  Future<UserModel> signUp(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return UserModel.fromFirebase(cred.user!);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Sign-up failed');
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
