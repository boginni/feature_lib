import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/services.dart';

import '../domain/contracts/auth_legal_document_repository.dart';

class AssetAuthLegalDocumentRepository implements AuthLegalDocumentRepository {
  const AssetAuthLegalDocumentRepository({this.bundle});

  final AssetBundle? bundle;

  @override
  Future<Result<String>> loadMarkdownAsset(String assetKey) async {
    try {
      final assetBundle = bundle ?? rootBundle;

      return Result.success(await assetBundle.loadString(assetKey));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
