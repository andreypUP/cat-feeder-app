import 'package:cat_feeder/features/auth/data/models/user_model.dart';
import 'package:cat_feeder/features/auth/domain/entities/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UserModel.fromFirebase maps fields', () {
    final model = UserModel(uid: 'abc', email: 'a@b.com', isAnonymous: false);
    expect(model, isA<AppUser>());
    expect(model.uid, 'abc');
    expect(model.email, 'a@b.com');
    expect(model.isAnonymous, false);
  });
}
