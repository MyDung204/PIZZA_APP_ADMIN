import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pizza_app_admin/src/blocs/authentication_bloc/authentication_bloc.dart';

import 'package:pizza_app_admin/src/modules/auth/blocs/sign_in_bloc/sign_in_bloc.dart';
import 'package:pizza_app_admin/src/modules/auth/views/login_screen.dart';
import 'package:pizza_app_admin/src/modules/base/views/base_screen.dart';
import 'package:pizza_app_admin/src/modules/home/views/home_screen.dart';
import 'package:pizza_app_admin/src/modules/splash/views/splash_screen.dart';

final _navKey =  GlobalKey<NavigatorState>();
final _shellNavigationKey =  GlobalKey<NavigatorState>();

GoRouter router (AuthenticationBloc authBloc) {

  return GoRouter(
    navigatorKey: _navKey,
    initialLocation: '/',
    redirect: (context, state) {
      final authStatus = authBloc.state.status;
      final isGoingToLogin = state.matchedLocation == '/login';
      final isGoingToSplash = state.matchedLocation == '/';

      if (authStatus == AuthenticationStatus.unknown) return null;

      // CHỈ redirect khi location thực sự khác với đích đến mong muốn
      if (authStatus == AuthenticationStatus.unauthenticated && !isGoingToLogin) {
        return '/login';
      }

      if (authStatus == AuthenticationStatus.authenticated && (isGoingToLogin || isGoingToSplash)) {
        return '/home';
      }

      return null;
      },
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigationKey,
        builder: (context, state, child) {
          if (state.fullPath == '/login' || state.fullPath == '/'){
            return child;
          } else {
            return BaseScreen(child);
          }
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => BlocProvider<AuthenticationBloc>.value(
              value: BlocProvider.of<AuthenticationBloc>(context),
              child: const SplashScreen(),
            ),
          ),
          GoRoute(
            path: '/login',
            builder: (context, state) => BlocProvider<AuthenticationBloc>.value(
              value: BlocProvider.of<AuthenticationBloc>(context),
              child: BlocProvider<SignInBloc>(
                create: (context) => SignInBloc(
                    context.read<AuthenticationBloc>().userRepository
                ),
                child: const SignInScreen(),
              ),
            ),
          ),
          GoRoute(
            path: '/home',
            builder: (context, state) => BlocProvider<AuthenticationBloc>.value(
              value: BlocProvider.of<AuthenticationBloc>(context),
              child: const HomeScreen(),
            ),
          ),
        ]
      )

    ]
  );

}