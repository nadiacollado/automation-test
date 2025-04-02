import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:automation_test/core/common_widgets/common_scaffold.dart';
import 'package:automation_test/features/authentication/presentation/email_verification/email_verification_screen.dart';
import 'package:automation_test/features/authentication/presentation/forgot_password_screen/forgot_password_screen.dart';
import 'package:automation_test/features/authentication/presentation/login_screen/login_screen.dart';
import 'package:automation_test/features/authentication/presentation/sign_up_screen/sign_up_screen.dart';
import 'package:automation_test/features/counter/presentation/counter_screen.dart';
import 'package:automation_test/features/navigation/app_router.dart';
import 'package:automation_test/features/profile/presentation/edit_user_profile_screen.dart';
import 'package:automation_test/features/profile/presentation/user_profile_screen.dart';
import 'package:go_router/go_router.dart';

final ProviderFamily<GoRouter, String> testRouterProvider =
    Provider.family<GoRouter, String>(
        (Ref<GoRouter> ref, String initialLocation) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoute.login.path,
        name: AppRoute.login.name,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<dynamic>(
          child: CommonScaffold(LoginScreen()),
        ),
        routes: <RouteBase>[
          GoRoute(
            path: AppRoute.signUp.path,
            name: AppRoute.signUp.name,
            pageBuilder: (BuildContext context, GoRouterState state) =>
                const NoTransitionPage<dynamic>(
              child: CommonScaffold(SignUpScreen()),
            ),
          ),
          GoRoute(
            path: AppRoute.forgotPassword.path,
            name: AppRoute.forgotPassword.name,
            pageBuilder: (BuildContext context, GoRouterState state) =>
                const NoTransitionPage<dynamic>(
              child: CommonScaffold(ForgotPasswordScreen()),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoute.verifyEmail.path,
        name: AppRoute.verifyEmail.name,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<dynamic>(
          child: CommonScaffold(EmailVerificationScreen()),
        ),
      ),
      GoRoute(
        path: AppRoute.counter.path,
        name: AppRoute.counter.name,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<dynamic>(
          child: CommonScaffold(CounterScreen()),
        ),
      ),
      GoRoute(
        path: AppRoute.profile.path,
        name: AppRoute.profile.name,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<dynamic>(
          child: CommonScaffold(UserProfileScreen()),
        ),
        routes: <RouteBase>[
          GoRoute(
            path: AppRoute.editProfile.path,
            name: AppRoute.editProfile.name,
            pageBuilder: (BuildContext context, GoRouterState state) =>
                const NoTransitionPage<dynamic>(
              child: CommonScaffold(EditUserProfileScreen()),
            ),
          ),
        ],
      ),
    ],
  );
});
