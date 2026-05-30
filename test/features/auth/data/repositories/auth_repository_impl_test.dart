import 'package:cat_feeder/core/error/exceptions.dart';
import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cat_feeder/features/auth/data/models/user_model.dart';
import 'package:cat_feeder/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDataSource extends Mock implements AuthRemoteDataSource {}

void main() {
  late _MockDataSource ds;
  late AuthRepositoryImpl repo;

  setUp(() {
    ds = _MockDataSource();
    repo = AuthRepositoryImpl(ds);
  });

  test('signIn returns Success<AppUser> on success', () async {
    when(() => ds.signIn('a@b.com', 'pw')).thenAnswer(
      (_) async => const UserModel(uid: 'u1', email: 'a@b.com', isAnonymous: false),
    );

    final result = await repo.signIn('a@b.com', 'pw');

    expect(result, isA<Success>());
    expect((result as Success).value.uid, 'u1');
  });

  test('signIn maps AuthException to AuthFailure', () async {
    when(() => ds.signIn(any(), any())).thenThrow(AuthException('bad creds'));

    final result = await repo.signIn('a@b.com', 'pw');

    expect(result, isA<FailureResult>());
    expect((result as FailureResult).failure.message, 'bad creds');
  });
}
