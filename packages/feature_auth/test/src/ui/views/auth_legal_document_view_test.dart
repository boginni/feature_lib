import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_url_opener/feature_url_opener.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _LabelAuthTexts implements AuthTextsEntity {
  const _LabelAuthTexts();

  @override
  String Function(AuthFailureReasonEnum reason) get failure =>
      (reason) => 'failure ${reason.name}';

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final name = invocation.memberName.toString().split('"')[1];

    return invocation.isGetter ? name : super.noSuchMethod(invocation);
  }
}

class _IgnoringAuthNavigator implements AuthNavigator {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key != 'assets/legal/terms.md') {
      throw FlutterError('Unable to load asset: $key');
    }

    final bytes = utf8.encode('Terms from an asset');

    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

class _RecordingUrlOpener implements UrlOpener {
  _RecordingUrlOpener();

  final openedUrls = <Uri>[];
  bool opens = true;

  @override
  Future<bool> open(Uri uri) async {
    openedUrls.add(uri);

    return opens;
  }
}

void main() {
  final termsUri = Uri.parse('https://example.com/terms');
  late _RecordingUrlOpener urlOpener;
  late Future<Result<String>> Function() loadMarkdown;

  setUp(() {
    urlOpener = _RecordingUrlOpener();
    loadMarkdown = () async => const Result.success(
      '# Terms\n\nRead [this](https://example.com/more).',
    );
  });

  AuthLegalEntity legalWith(AuthLegalContentEntity content) {
    return AuthLegalEntity(
      agreementNotice: 'notice',
      documents: [
        AuthLegalDocumentEntity(id: 'terms', title: 'Terms', content: content),
      ],
      onOpenDocumentPage: (documentId) {},
      thisDocumentIsNotAvailableYet: 'Not available yet',
      itOpenedInYourBrowser: 'Opened in your browser',
      openAgain: 'Open again',
    );
  }

  Future<void> openPage(
    WidgetTester tester,
    AuthLegalContentEntity content, {
    String documentId = 'terms',
    bool canShowWebPages = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AuthLegalDocumentView(
          controller: AuthLegalDocumentController(
            urlOpener,
            AssetAuthLegalDocumentRepository(bundle: _FakeAssetBundle()),
            store: AuthLegalDocumentStore(),
            documentId: documentId,
          ),
          settings: AuthViewSettings(
            textsOf: (context) => const _LabelAuthTexts(),
            navigator: _IgnoringAuthNavigator(),
            urlOpener: urlOpener,
            legalOf: (context) => legalWith(content),
            webPageBuilder: canShowWebPages
                ? (context, uri) => Text('web page $uri')
                : null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('given a placeholder when opened '
      'then says the document is not available yet', (tester) async {
    await openPage(tester, const AuthLegalContentEntity.placeholder());

    expect(find.text('Terms'), findsWidgets);
    expect(find.text('Not available yet'), findsOneWidget);
  });

  testWidgets('given markdown when opened '
      'then draws it and opens its links in the browser', (tester) async {
    await openPage(tester, AuthLegalContentEntity.markdown(loadMarkdown));

    expect(find.textContaining('Read', findRichText: true), findsOneWidget);
    expect(find.text('# Terms'), findsNothing);

    await tester.tap(find.textContaining('this', findRichText: true));
    expect(urlOpener.openedUrls, [Uri.parse('https://example.com/more')]);
  });

  testWidgets('given markdown that fails to load when trying again '
      'then shows it', (tester) async {
    var attempts = 0;
    Future<Result<String>> loadOnSecondAttempt() async {
      attempts++;

      return attempts == 1
          ? const Result<String>.failure(
              AuthFailure(
                AuthFailureReasonEnum.serverUnavailable,
                StackTrace.empty,
              ),
            )
          : const Result.success('Loaded terms');
    }

    await openPage(
      tester,
      AuthLegalContentEntity.markdown(loadOnSecondAttempt),
    );
    expect(find.text('failure serverUnavailable'), findsOneWidget);

    await tester.tap(find.text('tryAgain'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Loaded terms', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('given a web page and a web view when opened '
      'then shows it inside the app', (tester) async {
    await openPage(
      tester,
      AuthLegalContentEntity.webPage(termsUri),
      canShowWebPages: true,
    );

    expect(find.text('web page $termsUri'), findsOneWidget);
    expect(urlOpener.openedUrls, isEmpty);
  });

  testWidgets('given a web page and no web view when opened '
      'then opens the browser and can open it again', (tester) async {
    await openPage(tester, AuthLegalContentEntity.webPage(termsUri));

    expect(find.text('Opened in your browser'), findsOneWidget);

    await tester.tap(find.text('Open again'));
    expect(urlOpener.openedUrls, [termsUri, termsUri]);
  });

  testWidgets('given an external url that nothing opens when opened '
      'then explains it', (tester) async {
    urlOpener.opens = false;

    await openPage(tester, AuthLegalContentEntity.externalUrl(termsUri));

    expect(find.text('failure unknown'), findsOneWidget);
  });

  testWidgets('given an unknown document id when opened '
      'then says the link is invalid', (tester) async {
    await openPage(
      tester,
      const AuthLegalContentEntity.placeholder(),
      documentId: 'cookies',
    );

    expect(find.text('invalidLink'), findsOneWidget);
  });

  testWidgets('given a markdown asset when opened then draws it', (
    tester,
  ) async {
    await openPage(
      tester,
      const AuthLegalContentEntity.markdownAsset('assets/legal/terms.md'),
    );

    expect(
      find.textContaining('Terms from an asset', findRichText: true),
      findsOneWidget,
    );
  });
}
