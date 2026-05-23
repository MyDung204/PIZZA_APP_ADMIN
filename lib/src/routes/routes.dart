import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pizza_app_admin/src/blocs/authentication_bloc/authentication_bloc.dart';

import 'package:pizza_app_admin/src/modules/auth/blocs/sign_in_bloc/sign_in_bloc.dart';
import 'package:pizza_app_admin/src/modules/auth/views/login_screen.dart';
import 'package:pizza_app_admin/src/modules/base/views/base_screen.dart';
import 'package:pizza_app_admin/src/modules/create_pizza/views/create_pizza_screen.dart';
import 'package:pizza_app_admin/src/modules/home/views/home_screen.dart';
import 'package:pizza_app_admin/src/modules/splash/views/splash_screen.dart';

final _navKey = GlobalKey<NavigatorState>();
final _shellNavigationKey = GlobalKey<NavigatorState>();

GoRouter router(AuthenticationBloc authBloc) {
  return GoRouter(
    navigatorKey: _navKey,
    initialLocation: '/home', // Bắt đầu ở màn hình home để test UI
    redirect: (context, state) {
      // Tạm thời trả về null để không bị đá về màn hình login
      return null;
    },
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigationKey,
        builder: (context, state, child) {
          // Bọc BaseScreen (chứa thanh menu) cho mọi màn hình ngoại trừ /login và /
          if (state.fullPath == '/login' || state.fullPath == '/') {
            return child;
          } else {
            return BlocProvider<SignInBloc>(
              create: (context) => SignInBloc(
                  context.read<AuthenticationBloc>().userRepository
              ),
              child: BaseScreen(child)
            );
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
                  context.read<AuthenticationBloc>().userRepository,
                ),
                child: const SignInScreen(),
              ),
            ),
          ),
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
            ),
          GoRoute(
            path: '/create',
            builder: (context, state) => const CreatePizzaScreen(),
            ),
        ],
      )
    ],
  );
}