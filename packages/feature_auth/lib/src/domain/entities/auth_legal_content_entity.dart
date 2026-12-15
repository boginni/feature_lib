import 'package:error_handler_with_result/error_handler_with_result.dart';

sealed class AuthLegalContentEntity {
  const AuthLegalContentEntity();

  const factory AuthLegalContentEntity.placeholder() =
      AuthLegalPlaceholderContentEntity;

  const factory AuthLegalContentEntity.markdown(
    Future<Result<String>> Function() loadMarkdown,
  ) = AuthLegalMarkdownContentEntity;

  const factory AuthLegalContentEntity.markdownAsset(String assetKey) =
      AuthLegalMarkdownAssetContentEntity;

  const factory AuthLegalContentEntity.webPage(Uri uri) =
      AuthLegalWebPageContentEntity;

  const factory AuthLegalContentEntity.externalUrl(Uri uri) =
      AuthLegalExternalUrlContentEntity;
}

class AuthLegalPlaceholderContentEntity extends AuthLegalContentEntity {
  const AuthLegalPlaceholderContentEntity();
}

class AuthLegalMarkdownContentEntity extends AuthLegalContentEntity {
  const AuthLegalMarkdownContentEntity(this.loadMarkdown);

  final Future<Result<String>> Function() loadMarkdown;
}

/// A markdown file among the app's assets, such as
/// `packages/app_assets/assets/legal/terms_of_service_en.md`.
class AuthLegalMarkdownAssetContentEntity extends AuthLegalContentEntity {
  const AuthLegalMarkdownAssetContentEntity(this.assetKey);

  final String assetKey;
}

/// Shown inside the app where `AuthViewSettings.webPageBuilder` is set, and
/// opened in the browser elsewhere.
class AuthLegalWebPageContentEntity extends AuthLegalContentEntity {
  const AuthLegalWebPageContentEntity(this.uri);

  final Uri uri;
}

class AuthLegalExternalUrlContentEntity extends AuthLegalContentEntity {
  const AuthLegalExternalUrlContentEntity(this.uri);

  final Uri uri;
}
