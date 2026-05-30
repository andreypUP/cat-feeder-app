import 'package:cat_feeder/features/auth/domain/entities/app_user.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

class UserModel extends AppUser {
  const UserModel({
    required super.uid,
    required super.email,
    required super.isAnonymous,
  });

  factory UserModel.fromFirebase(fb.User user) => UserModel(
        uid: user.uid,
        email: user.email,
        isAnonymous: user.isAnonymous,
      );
}
