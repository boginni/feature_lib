import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';

import '../../../fakes/failing_once_auth_session_datasource.dart';
import '../../../fakes/fake_auth_navigator.dart';
import '../../../fakes/fake_auth_texts.dart';

void main() {
  late List<SandboxMessageEntity> messages;
  late SandboxAuthDatasource backend;
  late AuthAdapter adapter;
  late FakeAuthNavigator navigator;
  late int guestUpgrades;
  late List<String> openedLinks;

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
    navigator = FakeAuthNavigator();
    guestUpgrades = 0;
    openedLinks = [];
  });

  AuthLegalEntity legalOf(BuildContext context) {
    return AuthLegalEntity(
      agreementNotice: 'agreementNotice',
      documents: const [
        AuthLegalDocumentEntity(
          id: 'termsOfService',
          title: 'termsOfService',
          content: AuthLegalContentEntity.placeholder(),
        ),
        AuthLegalDocumentEntity(
          id: 'privacyPolicy',
          title: 'privacyPolicy',
          content: AuthLegalContentEntity.placeholder(),
        ),
      ],
      onOpenDocumentPage: openedLinks.add,
      thisDocumentIsNotAvailableYet: 'thisDocumentIsNotAvailableYet',
      itOpenedInYourBrowser: 'itOpenedInYourBrowser',
      openAgain: 'openAgain',
    );
  }

  Future<void> openView(
    WidgetTester tester, {
    AuthAdapter? customAdapter,
    bool hasLegal = false,
  }) async {
    final store = AccountSettingsStore();
    addTearDown(store.dispose);

    final controller = AccountSettingsController(
      customAdapter ?? adapter,
      store: store,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AccountSettingsView(
            controller: controller,
            authSettings: AuthViewSettings(
              textsOf: (context) => const FakeAuthTexts(),
              navigator: navigator,
              legalOf: hasLegal ? legalOf : null,
            ),
            texts: fakeAccountSettingsTexts,
            onUpgradeGuest: () => guestUpgrades++,
          ),
        ),
      ),
    );
    controller.init();
    await tester.pumpAndSettle();
  }

  AuthAdapter withoutPasswordChange(AuthAdapter adapter) {
    return AuthAdapter(
      session: adapter.session,
      emailPassword: adapter.emailPassword,
      passwordRecovery: adapter.passwordRecovery,
      emailVerification: adapter.emailVerification,
    );
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> fillPasswordChange(
    WidgetTester tester, {
    required String currentPassword,
    required String newPassword,
    required String confirmation,
  }) async {
    final passwordFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );

    await tester.enterText(passwordFields.at(0), currentPassword);
    await tester.enterText(passwordFields.at(1), newPassword);
    await tester.enterText(passwordFields.at(2), confirmation);
    await tapText(tester, 'saveNewPassword');
  }

  testWidgets(
    'given no one signed in when opened then offers only to sign in',
    (tester) async {
      await openView(tester);

      expect(find.text('youAreNotSignedIn'), findsOneWidget);
      expect(find.text('signOut'), findsNothing);

      await tapText(tester, 'signIn');
      expect(navigator.openedPages, ['signIn']);
    },
  );

  testWidgets(
    'given an unverified user when opened then shows the email and verifies it',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await openView(tester);

      expect(find.text('ana@example.com'), findsOneWidget);
      expect(find.text('createAccount'), findsNothing);

      await tapText(tester, 'verifyYourEmail');
      expect(navigator.openedPages, ['emailVerification']);
    },
  );

  testWidgets(
    'given no in-app change when changing the password then emails the link',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      messages.clear();
      await openView(tester, customAdapter: withoutPasswordChange(adapter));

      await tapText(tester, 'changePassword');

      expect(messages.single.destination, 'ana@example.com');
      expect(messages.single.kind, SandboxMessageKindEnum.passwordReset);
      expect(find.text('emailSent'), findsOneWidget);
    },
  );

  testWidgets(
    'given no connection when sending the password link then explains it',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await openView(tester, customAdapter: withoutPasswordChange(adapter));
      backend.failNextRequest(AuthFailureReasonEnum.serverUnavailable);

      await tapText(tester, 'changePassword');

      expect(find.text('failure serverUnavailable'), findsOneWidget);
      expect(find.text('emailSent'), findsNothing);
    },
  );

  testWidgets(
    'given a user when signing out then goes back to the signed-out row',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await openView(tester);

      await tapText(tester, 'signOut');

      expect(find.text('youAreNotSignedIn'), findsOneWidget);
      expect((await adapter.session.currentUser()).success, isNull);
    },
  );

  testWidgets(
    'given a guest when signing out then asks first',
    (tester) async {
      await adapter.guest!.continueAsGuest();
      await openView(tester);

      await tapText(tester, 'signOut');
      expect(find.text('signOutAndLoseYourData'), findsOneWidget);

      await tapText(tester, 'cancel');
      expect((await adapter.session.currentUser()).success, isNotNull);

      await tapText(tester, 'signOut');
      await tapText(tester, 'signOut');
      expect((await adapter.session.currentUser()).success, isNull);
    },
  );

  testWidgets(
    'given a guest when opened then offers an account and no password',
    (tester) async {
      await adapter.guest!.continueAsGuest();
      await openView(tester);

      expect(find.text('guest'), findsOneWidget);
      expect(find.text('changePassword'), findsNothing);
      expect(find.text('verifyYourEmail'), findsNothing);

      await tapText(tester, 'createAccount');
      expect(guestUpgrades, 1);
    },
  );

  testWidgets(
    'given an adapter with only a session when opened '
    'then hides what it does not have',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await openView(
        tester,
        customAdapter: AuthAdapter(session: adapter.session),
      );

      expect(find.text('verifyYourEmail'), findsNothing);
      expect(find.text('changePassword'), findsNothing);
      expect(find.text('deleteAccount'), findsNothing);
      expect(find.text('signOut'), findsOneWidget);
    },
  );

  testWidgets(
    'given an open section when someone signs in then shows them',
    (tester) async {
      await openView(tester);

      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await tester.pumpAndSettle();

      expect(find.text('ana@example.com'), findsOneWidget);
    },
  );

  testWidgets(
    'given a session that fails to load when trying again then shows it',
    (tester) async {
      await openView(
        tester,
        customAdapter: createSandboxAuthAdapter(
          FailingOnceAuthSessionDatasource(),
          backend,
        ),
      );
      expect(find.text('failure serverUnavailable'), findsOneWidget);

      await tapText(tester, 'tryAgain');
      expect(find.text('youAreNotSignedIn'), findsOneWidget);
    },
  );

  testWidgets(
    'given a user when deleting the account then asks first and deletes it',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await openView(tester);

      await tapText(tester, 'deleteAccount');
      expect(find.text('deleteYourAccount'), findsOneWidget);

      await tapText(tester, 'cancel');
      expect((await adapter.session.currentUser()).success, isNotNull);

      await tapText(tester, 'deleteAccount');
      await tapText(tester, 'deleteAccount');

      expect(find.text('youAreNotSignedIn'), findsOneWidget);
      final signIn = await adapter.emailPassword!.signIn(
        'ana@example.com',
        'secret1',
      );
      expect(signIn.isFailure, isTrue);
    },
  );

  testWidgets(
    'given an old sign-in when deleting the account then explains it',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await openView(tester);
      backend.failNextRequest(AuthFailureReasonEnum.recentSignInRequired);

      await tapText(tester, 'deleteAccount');
      await tapText(tester, 'deleteAccount');

      expect(find.text('failure recentSignInRequired'), findsOneWidget);
      expect((await adapter.session.currentUser()).success, isNotNull);
    },
  );

  testWidgets(
    'given legal links when signed in or out then shows and opens them',
    (tester) async {
      await openView(tester, hasLegal: true);

      await tapText(tester, 'termsOfService');
      expect(openedLinks, ['termsOfService']);

      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await tester.pumpAndSettle();

      await tapText(tester, 'privacyPolicy');
      expect(openedLinks, ['termsOfService', 'privacyPolicy']);
    },
  );

  testWidgets(
    'given no legal links when opened then shows no legal rows',
    (tester) async {
      await openView(tester);

      expect(find.text('termsOfService'), findsNothing);
    },
  );

  testWidgets(
    'given a user when changing the name then the account shows the new one',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await openView(tester);

      await tapText(tester, 'name');
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        '  Ana Souza ',
      );
      await tapText(tester, 'save');

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Ana Souza'), findsWidgets);
      expect(
        (await adapter.session.currentUser()).success?.displayName,
        'Ana Souza',
      );
    },
  );

  testWidgets(
    'given a user when saving an empty name then the dialog says so',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await openView(tester);

      await tapText(tester, 'name');
      await tapText(tester, 'save');

      expect(find.text('nameCannotBeEmpty'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    },
  );

  testWidgets(
    'given a user when changing the password with the current one '
    'then the new one signs in and the old one no longer does',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      messages.clear();
      await openView(tester);

      await tapText(tester, 'changePassword');
      await fillPasswordChange(
        tester,
        currentPassword: 'secret1',
        newPassword: 'secret2',
        confirmation: 'secret2',
      );

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('yourPasswordWasChanged'), findsOneWidget);
      expect(messages, isEmpty);

      final oldSignIn = await adapter.emailPassword!.signIn(
        'ana@example.com',
        'secret1',
      );
      final newSignIn = await adapter.emailPassword!.signIn(
        'ana@example.com',
        'secret2',
      );

      expect(oldSignIn.isFailure, isTrue);
      expect(newSignIn.isSuccess, isTrue);
    },
  );

  testWidgets(
    'given a wrong current password when changing it '
    'then the dialog stays and says the credentials are wrong',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await openView(tester);

      await tapText(tester, 'changePassword');
      await fillPasswordChange(
        tester,
        currentPassword: 'wrong-one',
        newPassword: 'secret2',
        confirmation: 'secret2',
      );

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('failure invalidCredentials'), findsOneWidget);
    },
  );

  testWidgets(
    'given a confirmation that differs when changing the password '
    'then the field says so and nothing is sent',
    (tester) async {
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');
      await openView(tester);

      await tapText(tester, 'changePassword');
      await fillPasswordChange(
        tester,
        currentPassword: 'secret1',
        newPassword: 'secret2',
        confirmation: 'secret3',
      );

      expect(find.text('fieldError passwordsDoNotMatch'), findsOneWidget);

      final stillOldPassword = await adapter.emailPassword!.signIn(
        'ana@example.com',
        'secret1',
      );

      expect(stillOldPassword.isSuccess, isTrue);
    },
  );
}
