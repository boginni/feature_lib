import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

import '../../app/app_dependencies.dart';
import '../app_auth_settings.dart';

class LegalDocumentRouteConfig extends AppRouteConfig {
  static const basePath = 'legal';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['document']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return LegalDocumentRoute(documentId: params['document']);
  }
}

class LegalDocumentRoute extends AppRoute {
  LegalDocumentRoute({this.documentId});

  final String? documentId;

  late final store = AuthLegalDocumentStore();

  @override
  String toPath() => Uri(
    path: '/${LegalDocumentRouteConfig.basePath}',
    queryParameters: documentId == null ? null : {'document': documentId},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return AuthLegalDocumentView(
      controller: AuthLegalDocumentController(
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
        documentId: documentId,
      ),
      settings: const AppAuthSettings().view,
    );
  }
}
