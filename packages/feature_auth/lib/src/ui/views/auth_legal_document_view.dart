import 'package:flutter/material.dart';

import '../components/auth_legal_document_failure_component.dart';
import '../components/auth_legal_document_success_component.dart';
import '../controllers/auth_legal_document_controller.dart';
import '../controllers/auth_legal_document_store.dart';
import '../entities/auth_view_settings.dart';

/// The page of one document from `AuthViewSettings.legalOf`, for the app's
/// route of `AuthLegalEntity.onOpenDocumentPage`.
class AuthLegalDocumentView extends StatefulWidget {
  const AuthLegalDocumentView({
    super.key,
    required this.controller,
    required this.settings,
    this.maxDocumentWidth = 760,
  });

  final AuthLegalDocumentController controller;
  final AuthViewSettings settings;
  final double maxDocumentWidth;

  @override
  State<AuthLegalDocumentView> createState() => _AuthLegalDocumentViewState();
}

class _AuthLegalDocumentViewState extends State<AuthLegalDocumentView> {
  AuthLegalDocumentController get controller => widget.controller;

  AuthLegalDocumentStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initDocument(context);
    });
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  void initDocument(BuildContext context) {
    controller.init(
      legal: widget.settings.legalOf?.call(context),
      canShowWebPages: widget.settings.webPageBuilder != null,
    );
  }

  void close() {
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    final texts = settings.textsOf(context);
    final legal = settings.legalOf?.call(context);

    return ValueListenableBuilder(
      valueListenable: store,
      builder: (context, state, child) {
        final title = switch (state) {
          AuthLegalDocumentStoreInitialState() => '',
          AuthLegalDocumentStoreLoadingState(:final document) ||
          AuthLegalDocumentStoreSuccessState(:final document) => document.title,
          AuthLegalDocumentStoreFailureState(:final document) =>
            document?.title ?? '',
        };

        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SafeArea(
            child: switch (state) {
              AuthLegalDocumentStoreInitialState() => const SizedBox.shrink(),
              AuthLegalDocumentStoreLoadingState() => const Center(
                child: CircularProgressIndicator(),
              ),
              AuthLegalDocumentStoreSuccessState(
                :final document,
                :final display,
              ) =>
                AuthLegalDocumentSuccessComponent(
                  document: document,
                  display: display,
                  legal: legal,
                  texts: texts,
                  maxContentWidth: settings.maxContentWidth,
                  maxDocumentWidth: widget.maxDocumentWidth,
                  webPageBuilder: settings.webPageBuilder,
                  onOpenLink: controller.openLink,
                  onOpenAgain: (uri) => controller.openInBrowser(document, uri),
                  onClose: close,
                ),
              AuthLegalDocumentStoreFailureState(
                :final reason,
                :final document,
              ) =>
                AuthLegalDocumentFailureComponent(
                  reason: reason,
                  isDocumentMissing: document == null,
                  texts: texts,
                  maxContentWidth: settings.maxContentWidth,
                  onTryAgain: () => initDocument(context),
                  onClose: close,
                ),
            },
          ),
        );
      },
    );
  }
}
