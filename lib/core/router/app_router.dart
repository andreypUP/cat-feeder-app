import 'dart:async';

import 'package:cat_feeder/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cat_feeder/features/auth/presentation/bloc/auth_state.dart';
import 'package:cat_feeder/features/auth/presentation/pages/login_page.dart';
import 'package:cat_feeder/features/auth/presentation/pages/register_page.dart';
import 'package:cat_feeder/legacy_home.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Bridges a Bloc stream to a Listenable for go_router refresh.
class _BlocRefresh extends ChangeNotifier {
  late final StreamSubscription _sub;
  _BlocRefresh(Stream stream) {
    notifyListeners();
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _BlocRefresh(authBloc.stream),
    redirect: (context, state) {
      final status = authBloc.state.status;
      final loggingIn =
          state.matchedLocation == '/login' || state.matchedLocation == '/register';
      if (status == AuthStatus.unknown) return null;
      final authed = status == AuthStatus.authenticated;
      if (!authed && !loggingIn) return '/login';
      if (authed && loggingIn) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomeScreenPlaceholder()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
    ],
  );
}

/// Temporary: routes to the legacy home until Phase 3 replaces it.
class HomeScreenPlaceholder extends StatelessWidget {
  const HomeScreenPlaceholder({super.key});
  @override
  Widget build(BuildContext context) => const CatFeederHome();
}
