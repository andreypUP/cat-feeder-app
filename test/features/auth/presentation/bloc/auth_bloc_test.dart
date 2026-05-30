import 'package:bloc_test/bloc_test.dart';
import 'package:cat_feeder/core/error/failures.dart';
import 'package:cat_feeder/core/result/result.dart';
import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/auth/domain/entities/app_user.dart';
import 'package:cat_feeder/features/auth/domain/usecases/sign_in.dart';
import 'package:cat_feeder/features/auth/domain/usecases/sign_out.dart';
import 'package:cat_feeder/features/auth/domain/usecases/sign_up.dart';
import 'package:cat_feeder/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:cat_feeder/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cat_feeder/features/auth/presentation/bloc/auth_event.dart';
import 'package:cat_feeder/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatch extends Mock implements WatchAuthState {}
class _MockSignIn extends Mock implements SignIn {}
class _MockSignUp extends Mock implements SignUp {}
class _MockSignOut extends Mock implements SignOut {}

void main() {
  late _MockWatch watch;
  late _MockSignIn signIn;
  late _MockSignUp signUp;
  late _MockSignOut signOut;

  setUpAll(() {
    registerFallbackValue(const AuthParams('', ''));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    watch = _MockWatch();
    signIn = _MockSignIn();
    signUp = _MockSignUp();
    signOut = _MockSignOut();
    when(() => watch(any())).thenAnswer((_) => const Stream.empty());
  });

  AuthBloc build() => AuthBloc(watch, signIn, signUp, signOut);

  blocTest<AuthBloc, AuthState>(
    'emits submitting then error on failed sign-in',
    build: () {
      when(() => signIn(any())).thenAnswer(
        (_) async => const FailureResult(AuthFailure('bad creds')),
      );
      return build();
    },
    act: (b) => b.add(const AuthSignInRequested('a@b.com', 'pw')),
    expect: () => [
      const AuthState(status: AuthStatus.submitting),
      const AuthState(
          status: AuthStatus.unauthenticated, errorMessage: 'bad creds'),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'AuthUserChanged with user -> authenticated',
    build: build,
    act: (b) => b.add(const AuthUserChanged(
        AppUser(uid: 'u1', email: 'a@b.com', isAnonymous: false))),
    expect: () => [
      const AuthState(
        status: AuthStatus.authenticated,
        user: AppUser(uid: 'u1', email: 'a@b.com', isAnonymous: false),
      ),
    ],
  );
}
