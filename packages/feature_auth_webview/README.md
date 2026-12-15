# feature_auth_webview

Shows the web pages of `feature_auth`'s terms and privacy documents (`AuthLegalContentEntity.webPage`) inside the app, with `webview_flutter`.

```dart
AuthViewSettings(
  textsOf: getAppAuthTexts,
  navigator: const AppAuthNavigator(),
  legalOf: getAppAuthLegal,
  webPageBuilder: createWebViewPageBuilder(),
)
```

- `webview_flutter` runs on Android, iOS and macOS. Elsewhere (Linux, Windows, the web) `createWebViewPageBuilder()` gives `null`, and `feature_auth` opens those pages in the browser.
- It is its own package so that apps with only markdown or links don't carry `webview_flutter`'s native code.
- macOS sandboxed apps need the `com.apple.security.network.client` entitlement.
