import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../auth/routes/auth_action_route.dart';
import '../auth/routes/email_verification_route.dart';
import '../auth/routes/legal_document_route.dart';
import '../auth/routes/one_time_code_route.dart';
import '../auth/routes/password_recovery_route.dart';
import '../auth/routes/password_reset_route.dart';
import '../auth/routes/sign_in_route.dart';
import '../auth/routes/sign_up_route.dart';
import '../history/history_route.dart';
import '../settings/settings_route.dart';
import '../shell/shell_route.dart';
import '../splash/splash_route.dart';

class AppRoutes {
  AppRoutes({this.initialPath = ''});

  final String initialPath;

  GoRouter? _router;

  final navigatorKey = GlobalKey<NavigatorState>();

  GoRouter get routes {
    return _router ??= GoRouter(
      initialLocation: initialPath.isEmpty
          ? SplashRoute().toPath()
          : initialPath,
      navigatorKey: navigatorKey,
      routes: [
        CustomGoRoute(
          config: SplashRouteConfig(),
        ),
        CustomGoRoute(
          config: ShellRouteConfig(),
        ),
        CustomGoRoute(
          config: HistoryRouteConfig(),
        ),
        CustomGoRoute(
          config: SettingsRouteConfig(),
        ),
        CustomGoRoute(
          config: SignInRouteConfig(),
        ),
        CustomGoRoute(
          config: SignUpRouteConfig(),
        ),
        CustomGoRoute(
          config: PasswordRecoveryRouteConfig(),
        ),
        CustomGoRoute(
          config: PasswordResetRouteConfig(),
        ),
        CustomGoRoute(
          config: OneTimeCodeRouteConfig(),
        ),
        CustomGoRoute(
          config: EmailVerificationRouteConfig(),
        ),
        CustomGoRoute(
          config: AuthActionRouteConfig(),
        ),
        CustomGoRoute(
          config: LegalDocumentRouteConfig(),
        ),
      ],
    );
  }
}
