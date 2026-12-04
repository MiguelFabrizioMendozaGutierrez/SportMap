import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/court.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../views/auth_page.dart';
import '../views/home_page.dart';
import '../views/court_form_page.dart';
import '../views/court_detail_page.dart';
import '../views/court_route_page.dart';

GoRouter buildRouter(AuthViewModel auth) => GoRouter(
  initialLocation: '/splash',
  refreshListenable: auth,
  redirect: (context, state) {
    if (auth.setupError != null)
      return state.uri.path == '/setup' ? null : '/setup';
    final public = [
      '/splash',
      '/login',
      '/register',
      '/reset',
    ].contains(state.uri.path);
    if (auth.user == null && !public) return '/login';
    if (auth.user != null && public) return '/home';
    return null;
  },
  routes: [
    GoRoute(
      path: '/setup',
      builder: (_, _) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Configura Firebase para iniciar SportMap. Consulta docs/CONFIGURACION.md.\n\n${auth.setupError}',
            ),
          ),
        ),
      ),
    ),
    GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
    GoRoute(
      path: '/login',
      builder: (_, _) => const AuthPage(mode: AuthMode.login),
    ),
    GoRoute(
      path: '/register',
      builder: (_, _) => const AuthPage(mode: AuthMode.register),
    ),
    GoRoute(
      path: '/reset',
      builder: (_, _) => const AuthPage(mode: AuthMode.reset),
    ),
    GoRoute(path: '/home', builder: (_, _) => const HomePage()),
    GoRoute(path: '/new', builder: (_, _) => const CourtFormPage()),
    GoRoute(
      path: '/edit',
      builder: (_, state) => CourtFormPage(court: state.extra as Court),
    ),
    GoRoute(
      path: '/court',
      builder: (_, state) => CourtDetailPage(court: state.extra as Court),
    ),
    GoRoute(
      path: '/route',
      builder: (_, state) => CourtRoutePage(court: state.extra as Court),
    ),
  ],
);
