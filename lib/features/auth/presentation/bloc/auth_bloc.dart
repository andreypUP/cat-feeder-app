import 'dart:async';

import 'package:cat_feeder/core/usecases/usecase.dart';
import 'package:cat_feeder/features/auth/domain/entities/app_user.dart';
import 'package:cat_feeder/features/auth/domain/usecases/sign_in.dart';
import 'package:cat_feeder/features/auth/domain/usecases/sign_out.dart';
import 'package:cat_feeder/features/auth/domain/usecases/sign_up.dart';
import 'package:cat_feeder/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:cat_feeder/features/auth/presentation/bloc/auth_event.dart';
import 'package:cat_feeder/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@singleton
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final WatchAuthState _watchAuthState;
  final SignIn _signIn;
  final SignUp _signUp;
  final SignOut _signOut;
  StreamSubscription<AppUser?>? _sub;

  AuthBloc(this._watchAuthState, this._signIn, this._signUp, this._signOut)
      : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthUserChanged>(_onUserChanged);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthSignOutRequested>(_onSignOut);
  }

  void _onStarted(AuthStarted event, Emitter<AuthState> emit) {
    _sub?.cancel();
    _sub = _watchAuthState(const NoParams()).listen(
      (user) => add(AuthUserChanged(user)),
    );
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    if (event.user == null) {
      emit(state.copyWith(status: AuthStatus.unauthenticated, user: null));
    } else {
      emit(state.copyWith(status: AuthStatus.authenticated, user: event.user));
    }
  }

  Future<void> _onSignIn(
      AuthSignInRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.submitting, errorMessage: null));
    final result = await _signIn(AuthParams(event.email, event.password));
    result.fold(
      (f) => emit(state.copyWith(
          status: AuthStatus.unauthenticated, errorMessage: f.message)),
      (_) {/* authStateChanges drives the authenticated state */},
    );
  }

  Future<void> _onSignUp(
      AuthSignUpRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.submitting, errorMessage: null));
    final result = await _signUp(AuthParams(event.email, event.password));
    result.fold(
      (f) => emit(state.copyWith(
          status: AuthStatus.unauthenticated, errorMessage: f.message)),
      (_) {},
    );
  }

  Future<void> _onSignOut(
      AuthSignOutRequested event, Emitter<AuthState> emit) async {
    await _signOut(const NoParams());
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
