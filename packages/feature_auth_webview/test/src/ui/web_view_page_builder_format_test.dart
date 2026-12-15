import 'package:feature_auth_webview/feature_auth_webview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('given each platform when asking for a web view '
      'then only Android, iOS and macOS have one', () {
    final canShowWebPages = {
      for (final platform in TargetPlatform.values)
        platform: WebViewPageBuilderFormat(
          platform: platform,
          isWeb: false,
        ).canShowWebPages,
    };

    expect(canShowWebPages, {
      TargetPlatform.android: true,
      TargetPlatform.iOS: true,
      TargetPlatform.macOS: true,
      TargetPlatform.linux: false,
      TargetPlatform.windows: false,
      TargetPlatform.fuchsia: false,
    });
  });

  test('given the web or Linux when building '
      'then gives no builder, so pages open in the browser', () {
    const web = WebViewPageBuilderFormat(
      platform: TargetPlatform.android,
      isWeb: true,
    );
    const linux = WebViewPageBuilderFormat(
      platform: TargetPlatform.linux,
      isWeb: false,
    );
    const android = WebViewPageBuilderFormat(
      platform: TargetPlatform.android,
      isWeb: false,
    );

    expect(web.builderOrNull(), isNull);
    expect(linux.builderOrNull(), isNull);
    expect(android.builderOrNull(), isNotNull);
  });
}
