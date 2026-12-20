import 'dart:async';

import 'package:app_l10n/app_l10n.dart';
import 'package:app_template/src/domain/environment_settings.dart';
import 'package:app_template/src/domain/repositories/device_runtime_repository.dart';
import 'package:app_template/src/domain/repositories/shorten_url_repository.dart';
import 'package:app_template/src/ui/app/app_dependencies.dart';
import 'package:app_template/src/ui/app/app_routes.dart';
import 'package:app_template/src/ui/app/controllers/app_controller.dart';
import 'package:app_template/src/ui/app/extensions/theme_data_extensions.dart';
import 'package:app_template/src/ui/auth/routes/auth_action_route.dart';
import 'package:app_template/src/ui/shell/shell_page.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_url_opener/feature_url_opener.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';

class _MockDeviceRuntimeRepository extends Mock
    implements DeviceRuntimeRepository {}

class _MockShortenUrlRepository extends Mock implements ShortenUrlRepository {}

class _RecordingUrlOpener implements UrlOpener {
  final openedUrls = <Uri>[];

  @override
  Future<bool> open(Uri uri) async {
    openedUrls.add(uri);

    return true;
  }
}

void main() {
  late List<SandboxMessageEntity> messages;
  late SandboxAuthDatasource backend;
  late AuthAdapter adapter;

  setUp(() {
    messages = [];
    backend = SandboxAuthDatasource(
      SandboxAccountsDatasource(InMemoryAuthSessionDatasource()),
      onMessageSent: messages.add,
      store: SandboxAuthStore(),
    );
    adapter = createSandboxAuthAdapter(
      InMemoryAuthSessionDatasource(),
      backend,
    );
  });

  tearDown(AppDependencies.restart);

  Future<void> openApp(
    WidgetTester tester,
    String path, {
    AuthAdapter? customAdapter,
  }) async {
    final shortenUrlRepository = _MockShortenUrlRepository();
    when(
      () => shortenUrlRepository.getRecentlyShortenedUrls(any()),
    ).thenAnswer((_) async => const Result.success([]));

    final appRoutes = AppRoutes();
    AppDependencies.registerSingleton(const EnvironmentSettings());
    AppDependencies.registerSingleton<AuthAdapter>(customAdapter ?? adapter);
    AppDependencies.registerSingleton<DeviceRuntimeRepository>(
      _MockDeviceRuntimeRepository(),
    );
    AppDependencies.registerSingleton<ShortenUrlRepository>(
      shortenUrlRepository,
    );

    final settings = Settings(
      InMemorySettingsDatasource(),
      plugins: const [AppearanceSettings()],
    );
    AppDependencies.registerSingleton(settings);
    AppDependencies.registerSingleton<UrlOpener>(_RecordingUrlOpener());
    AppDependencies.registerSingleton<AuthLegalDocumentRepository>(
      const AssetAuthLegalDocumentRepository(),
    );
    AppDependencies.registerSingleton(
      AppController(
        settings,
        appRoutes: appRoutes,
      ),
    );

    appRoutes.routes.go(path);
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData.light().withAppTheme(
          shouldUseCustomFont: false,
        ),
        routerConfig: appRoutes.routes,
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  Future<void> openLastEmailedLink(WidgetTester tester) async {
    final message = messages.last;
    final AppRoute link = AuthActionRoute(
      isEmailVerification:
          message.kind == SandboxMessageKindEnum.emailVerification,
      code: message.code,
    );

    unawaited(
      AppDependencies.get<AppController>().appRoutes.routes.push(
        link.toPath(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'given a new user when signing up and confirming the email '
    'then reaches the app',
    (tester) async {
      await openApp(tester, '/sign-in');
      await tapText(tester, "I don't have an account");

      await tester.enterText(field('Email'), 'ana@example.com');
      await tester.enterText(field('Password'), 'secret1');
      await tester.enterText(field('Confirm password'), 'secret1');
      await tapText(tester, 'Create account');

      expect(
        find.textContaining('link sent to ana@example.com'),
        findsOneWidget,
      );

      await tapText(tester, 'I verified my email');
      expect(find.text('Email not verified yet'), findsOneWidget);

      await openLastEmailedLink(tester);
      expect(find.text('Your email is verified'), findsOneWidget);

      await tapText(tester, 'Continue');
      expect(find.byType(ShellPage), findsOneWidget);
    },
  );

  testWidgets(
    'given invalid fields when signing in or up '
    'then shows each error and asks the server for nothing',
    (tester) async {
      await openApp(tester, '/sign-up');

      await tester.enterText(field('Email'), 'ana');
      await tester.enterText(field('Password'), '123');
      await tester.enterText(field('Confirm password'), '456');
      await tapText(tester, 'Create account');

      expect(find.text('Enter a valid email'), findsOneWidget);
      expect(
        find.text('Password must have at least 6 characters'),
        findsOneWidget,
      );
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect((await adapter.session.currentUser()).success, isNull);
    },
  );

  testWidgets(
    'given a wrong password when signing in '
    'then explains it and stays on the page',
    (tester) async {
      await openApp(tester, '/sign-in');

      await tester.enterText(field('Email'), 'ana@example.com');
      await tester.enterText(field('Password'), 'wrong');
      await tapText(tester, 'Sign in');

      expect(find.text('Wrong email or password'), findsOneWidget);
      expect(find.byType(SignInView), findsOneWidget);
    },
  );

  testWidgets(
    'given a guest when upgrading from the URL '
    'then keeps the same user id',
    (tester) async {
      await openApp(tester, '/sign-in');
      await tapText(tester, 'Continue without an account');
      expect(find.byType(ShellPage), findsOneWidget);
      final guest = (await adapter.session.currentUser()).success!;

      AppDependencies.get<AppController>().appRoutes.routes.go(
        '/sign-up?upgrade=true',
      );
      await tester.pumpAndSettle();
      expect(find.text('Create an account to keep your data'), findsOneWidget);

      await tester.enterText(field('Email'), 'ana@example.com');
      await tester.enterText(field('Password'), 'secret1');
      await tester.enterText(field('Confirm password'), 'secret1');
      await tapText(tester, 'Create account');

      final upgraded = (await adapter.session.currentUser()).success!;
      expect(upgraded.id, guest.id);
      expect(upgraded.isGuest, isFalse);
    },
  );

  testWidgets(
    'given an emailed code when typed wrong and then right '
    'then signs in',
    (tester) async {
      await openApp(tester, '/one-time-code');

      await tester.enterText(field('Email'), 'ana@example.com');
      await tapText(tester, 'Send code');
      expect(find.text('Enter the code sent to ana@example.com'), findsOne);

      await tester.enterText(field('Code'), '000000');
      await tapText(tester, 'Verify code');
      expect(find.text('This code is incorrect'), findsOneWidget);

      await tester.enterText(field('Code'), backend.oneTimeCode);
      await tapText(tester, 'Verify code');
      expect(find.byType(ShellPage), findsOneWidget);
    },
  );

  testWidgets(
    'given a forgotten password when following the emailed link '
    'then the new password signs in',
    (tester) async {
      await backend.signUp('ana@example.com', 'secret1');
      await openApp(tester, '/password-recovery');

      await tester.enterText(field('Email'), 'ana@example.com');
      await tapText(tester, 'Send link');
      expect(find.text('Check your email'), findsOneWidget);

      await openLastEmailedLink(tester);
      await tester.enterText(field('New password'), 'secret2');
      await tester.enterText(field('Confirm password'), 'secret2');
      await tapText(tester, 'Save new password');

      expect(find.text('Password changed'), findsOneWidget);
      final tokens = await backend.signIn('ana@example.com', 'secret2');
      expect(tokens.user.email, 'ana@example.com');
    },
  );

  testWidgets(
    'given links without their code when opened '
    'then each page copes',
    (tester) async {
      await openApp(tester, '/password-reset');
      expect(find.text('Invalid link'), findsOneWidget);

      AppDependencies.get<AppController>().appRoutes.routes.go(
        '/email-verification',
      );
      await tester.pumpAndSettle();
      expect(find.text('Sign in to verify your email'), findsOneWidget);
    },
  );

  testWidgets(
    'given an adapter with only Google when opening sign-in '
    'then shows nothing else',
    (tester) async {
      await openApp(
        tester,
        '/sign-in',
        customAdapter: AuthAdapter(
          session: adapter.session,
          provider: adapter.provider,
        ),
      );

      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Sign in with a code'), findsNothing);
      expect(find.text('Continue without an account'), findsNothing);

      await tapText(tester, 'Continue with Google');
      expect(find.byType(ShellPage), findsOneWidget);
    },
  );

  testWidgets(
    'given a slow server when the page closes before the answer '
    'then nothing breaks',
    (tester) async {
      final slowBackend = SandboxAuthDatasource(
        SandboxAccountsDatasource(InMemoryAuthSessionDatasource()),
        responseDelay: const Duration(seconds: 2),
        store: SandboxAuthStore(),
      );
      await openApp(
        tester,
        '/one-time-code',
        customAdapter: createSandboxAuthAdapter(
          InMemoryAuthSessionDatasource(),
          slowBackend,
        ),
      );

      await tester.enterText(field('Email'), 'ana@example.com');
      await tester.tap(find.text('Send code'));
      await tester.pump(const Duration(milliseconds: 100));
      AppDependencies.get<AppController>().appRoutes.routes.go(
        '/password-recovery',
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      expect(tester.takeException(), isNull);
      expect(find.byType(PasswordRecoveryView), findsOneWidget);
    },
  );

  testWidgets(
    'given a guest in the settings when creating an account from there '
    'then keeps the same user id and can sign out',
    (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final guest = (await adapter.guest!.continueAsGuest()).success;
      await openApp(tester, '/settings');
      await tapText(tester, 'Account');
      expect(find.text('Guest'), findsOneWidget);

      await tapText(tester, 'Create account');
      await tester.enterText(field('Email'), 'ana@example.com');
      await tester.enterText(field('Password'), 'secret1');
      await tester.enterText(field('Confirm password'), 'secret1');
      await tapText(tester, 'Create account');
      expect((await adapter.session.currentUser()).success!.id, guest.id);

      AppDependencies.get<AppController>().appRoutes.routes.go('/settings');
      await tester.pumpAndSettle();
      await tapText(tester, 'Account');
      expect(find.text('ana@example.com'), findsOneWidget);

      await tapText(tester, 'Appearance');
      expect(find.text('ana@example.com'), findsNothing);
      await tapText(tester, 'Account');
      expect(find.text('ana@example.com'), findsOneWidget);

      await tapText(tester, 'Sign out');
      expect(find.text('You are not signed in'), findsOneWidget);
    },
  );

  testWidgets(
    'given the sign-in page when opening the terms then shows the markdown',
    (tester) async {
      await openApp(tester, '/sign-in');

      expect(find.text('By continuing, you agree to our'), findsOneWidget);

      await tester.ensureVisible(find.text('Terms of Service'));
      await tester.tap(find.text('Terms of Service'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('1. Using the app', findRichText: true),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'given an unknown document in the link when opened then says so',
    (tester) async {
      await openApp(tester, '/legal?document=cookies');

      expect(find.text('Invalid link'), findsOneWidget);
    },
  );
}
