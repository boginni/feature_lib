import 'package:feature_url_opener/feature_url_opener.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/auth_provider_enum.dart';
import 'auth_legal_entity.dart';
import 'auth_navigator.dart';
import 'auth_texts_entity.dart';

class AuthViewSettings {
  const AuthViewSettings({
    required this.textsOf,
    required this.navigator,
    this.headerBuilder,
    this.providerIconBuilder,
    this.maxContentWidth = 420,
    this.legalOf,
    this.urlOpener = const UrlLauncherUrlOpener(),
    this.webPageBuilder,
  });

  final AuthTextsEntity Function(BuildContext context) textsOf;
  final AuthNavigator navigator;
  final WidgetBuilder? headerBuilder;
  final Widget Function(BuildContext context, AuthProviderEnum provider)?
  providerIconBuilder;
  final double maxContentWidth;

  /// Shown under the sign-in and sign-up forms and in the account settings.
  final AuthLegalEntity Function(BuildContext context)? legalOf;
  final UrlOpener urlOpener;

  /// Shows a web page inside the app, such as `createWebViewPageBuilder()` from
  /// `feature_auth_webview`. Without it, web pages open in the browser.
  final Widget Function(BuildContext context, Uri uri)? webPageBuilder;
}
