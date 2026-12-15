import 'package:feature_url_opener/feature_url_opener.dart';

import '../../domain/entities/auth_legal_content_entity.dart';
import '../../domain/entities/auth_legal_document_entity.dart';
import '../entities/auth_legal_entity.dart';

class AuthLegalController {
  const AuthLegalController(
    this.urlOpener, {
    required this.legal,
    required this.canShowWebPages,
  });

  final UrlOpener urlOpener;
  final AuthLegalEntity legal;
  final bool canShowWebPages;

  Future<void> open(AuthLegalDocumentEntity document) async {
    final uriOpenedOutside = switch (document.content) {
      AuthLegalExternalUrlContentEntity(:final uri) => uri,
      AuthLegalWebPageContentEntity(:final uri) when !canShowWebPages => uri,
      _ => null,
    };

    if (uriOpenedOutside == null) {
      legal.onOpenDocumentPage(document.id);

      return;
    }

    await urlOpener.open(uriOpenedOutside);
  }
}
