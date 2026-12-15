import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_url_opener/feature_url_opener.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _SignedOutSessionRepository implements AuthSessionRepository {
  const _SignedOutSessionRepository();

  @override
  Stream<AuthUserEntity?> watchUser() => Stream.value(null);

  @override
  Future<Result<AuthUserEntity?>> currentUser() async =>
      const Result.success(null);

  @override
  Future<Result<AuthUserEntity?>> reloadUser() async =>
      const Result.success(null);

  @override
  Future<Result<String?>> accessToken() async => const Result.success(null);

  @override
  Future<Result<void>> signOut() async => const Result.success();
}

class _LabelAuthTexts implements AuthTextsEntity {
  const _LabelAuthTexts();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final name = invocation.memberName.toString().split('"')[1];

    return invocation.isGetter ? name : super.noSuchMethod(invocation);
  }
}

class _RecordingUrlOpener implements UrlOpener {
  const _RecordingUrlOpener(this.openedUrls);

  final List<Uri> openedUrls;

  @override
  Future<bool> open(Uri uri) async {
    openedUrls.add(uri);

    return true;
  }
}

class _IgnoringAuthNavigator implements AuthNavigator {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  const adapter = AuthAdapter(session: _SignedOutSessionRepository());
  late List<String> openedLinks;
  late List<Uri> openedUrls;

  setUp(() {
    openedLinks = [];
    openedUrls = [];
  });

  AuthViewSettings settingsWith({
    required bool hasLegal,
    bool canShowWebPages = true,
  }) {
    return AuthViewSettings(
      textsOf: (context) => const _LabelAuthTexts(),
      navigator: _IgnoringAuthNavigator(),
      urlOpener: _RecordingUrlOpener(openedUrls),
      webPageBuilder: canShowWebPages
          ? (context, uri) => Text('web page $uri')
          : null,
      legalOf: hasLegal
          ? (context) => AuthLegalEntity(
              agreementNotice: 'By continuing you agree to',
              documents: [
                const AuthLegalDocumentEntity(
                  id: 'terms',
                  title: 'Terms of Service',
                  content: AuthLegalContentEntity.placeholder(),
                ),
                AuthLegalDocumentEntity(
                  id: 'privacy',
                  title: 'Privacy Policy',
                  content: AuthLegalContentEntity.webPage(
                    Uri.parse('https://example.com/privacy'),
                  ),
                ),
              ],
              onOpenDocumentPage: openedLinks.add,
              thisDocumentIsNotAvailableYet: 'Not available yet',
              itOpenedInYourBrowser: 'Opened in your browser',
              openAgain: 'Open again',
            )
          : null,
    );
  }

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: page)));
    await tester.pumpAndSettle();
  }

  testWidgets('given legal links when signing in '
      'then shows the notice and opens each link', (tester) async {
    await pumpPage(
      tester,
      SignInView(
        controller: SignInController(adapter, store: SignInStore()),
        settings: settingsWith(hasLegal: true),
      ),
    );

    expect(find.text('By continuing you agree to'), findsOneWidget);

    await tester.tap(find.text('Terms of Service'));
    await tester.tap(find.text('Privacy Policy'));
    expect(openedLinks, ['terms', 'privacy']);
  });

  testWidgets('given legal links when creating an account '
      'then shows the notice', (tester) async {
    await pumpPage(
      tester,
      SignUpView(
        controller: SignUpController(adapter, store: SignUpStore()),
        settings: settingsWith(hasLegal: true),
      ),
    );

    await tester.ensureVisible(find.text('Privacy Policy'));
    await tester.tap(find.text('Privacy Policy'));
    expect(openedLinks, ['privacy']);
  });

  testWidgets('given no legal links when signing in '
      'then shows no notice', (tester) async {
    await pumpPage(
      tester,
      SignInView(
        controller: SignInController(adapter, store: SignInStore()),
        settings: settingsWith(hasLegal: false),
      ),
    );

    expect(find.text('By continuing you agree to'), findsNothing);
  });

  testWidgets('given web pages cannot be shown in the app when opening one '
      'then it opens in the browser', (tester) async {
    await pumpPage(
      tester,
      SignInView(
        controller: SignInController(adapter, store: SignInStore()),
        settings: settingsWith(hasLegal: true, canShowWebPages: false),
      ),
    );

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(openedLinks, isEmpty);
    expect(openedUrls, [Uri.parse('https://example.com/privacy')]);
  });
}
