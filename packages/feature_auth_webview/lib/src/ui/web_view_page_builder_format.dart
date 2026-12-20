import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'views/auth_web_view_page.dart';

/// `webview_flutter` 4.14 runs on Android, iOS and macOS only.
class WebViewPageBuilderFormat {
  const WebViewPageBuilderFormat({required this.platform, required this.isWeb});

  final TargetPlatform platform;
  final bool isWeb;

  bool get canShowWebPages {
    const platformsWithWebView = {
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    };

    return !isWeb && platformsWithWebView.contains(platform);
  }

  Widget Function(BuildContext context, Uri uri)? builderOrNull() {
    if (canShowWebPages == false) {
      return null;
    }

    return (context, uri) {
      return AuthWebViewPage(uri: uri);
    };
  }
}

/// For `AuthViewSettings.webPageBuilder`: `null` where there is no web view,
/// so the pages open in the browser there.
Widget Function(BuildContext context, Uri uri)? createWebViewPageBuilder() {
  return WebViewPageBuilderFormat(
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
  ).builderOrNull();
}
