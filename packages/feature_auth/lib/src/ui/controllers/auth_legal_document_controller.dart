import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_url_opener/feature_url_opener.dart';

import '../../domain/contracts/auth_legal_document_repository.dart';
import '../../domain/entities/auth_failure.dart';
import '../../domain/entities/auth_failure_reason_enum.dart';
import '../../domain/entities/auth_legal_content_entity.dart';
import '../../domain/entities/auth_legal_document_entity.dart';
import '../entities/auth_legal_entity.dart';
import 'auth_legal_document_store.dart';

class AuthLegalDocumentController {
  const AuthLegalDocumentController(
    this.urlOpener,
    this.documentRepository, {
    required this.store,
    required this.documentId,
  });

  final UrlOpener urlOpener;
  final AuthLegalDocumentRepository documentRepository;
  final AuthLegalDocumentStore store;
  final String? documentId;

  Future<void> init({
    required AuthLegalEntity? legal,
    required bool canShowWebPages,
  }) async {
    final documents = legal?.documents ?? const <AuthLegalDocumentEntity>[];
    final document = documents
        .where((document) => document.id == documentId)
        .firstOrNull;

    if (document == null) {
      store.state = const AuthLegalDocumentStoreState.failure(
        AuthFailureReasonEnum.expiredCode,
      );

      return;
    }

    switch (document.content) {
      case AuthLegalPlaceholderContentEntity():
        store.state = AuthLegalDocumentStoreState.success(
          document,
          const AuthLegalDocumentDisplayState.placeholder(),
        );
      case AuthLegalMarkdownContentEntity(:final loadMarkdown):
        await _loadMarkdown(document, loadMarkdown);
      case AuthLegalMarkdownAssetContentEntity(:final assetKey):
        await _loadMarkdown(
          document,
          () => documentRepository.loadMarkdownAsset(assetKey),
        );
      case AuthLegalWebPageContentEntity(:final uri) when canShowWebPages:
        store.state = AuthLegalDocumentStoreState.success(
          document,
          AuthLegalDocumentDisplayState.webPage(uri),
        );
      case AuthLegalWebPageContentEntity(:final uri):
        await openInBrowser(document, uri);
      case AuthLegalExternalUrlContentEntity(:final uri):
        await openInBrowser(document, uri);
    }
  }

  Future<void> openInBrowser(AuthLegalDocumentEntity document, Uri uri) async {
    final hasOpened = await urlOpener.open(uri);

    store.state = hasOpened
        ? AuthLegalDocumentStoreState.success(
            document,
            AuthLegalDocumentDisplayState.openedInBrowser(uri),
          )
        : AuthLegalDocumentStoreState.failure(
            AuthFailureReasonEnum.unknown,
            document: document,
          );
  }

  Future<void> openLink(String url) async {
    final uri = Uri.tryParse(url);

    if (uri != null) {
      await urlOpener.open(uri);
    }
  }

  Future<void> _loadMarkdown(
    AuthLegalDocumentEntity document,
    Future<Result<String>> Function() loadMarkdown,
  ) async {
    store.state = AuthLegalDocumentStoreState.loading(document);
    final result = await loadMarkdown();

    if (result.isSuccess) {
      store.state = AuthLegalDocumentStoreState.success(
        document,
        AuthLegalDocumentDisplayState.markdown(result.success),
      );

      return;
    }

    final failure = result.failure;
    final reason = failure is AuthFailure
        ? failure.reason
        : AuthFailureReasonEnum.unknown;

    store.state = AuthLegalDocumentStoreState.failure(
      reason,
      document: document,
    );

    if (failure.isFatal) {
      failure.throwError();
    }
  }
}
