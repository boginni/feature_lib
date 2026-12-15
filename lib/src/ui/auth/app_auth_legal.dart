import 'package:app_assets/app_assets.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

import 'routes/legal_document_route.dart';

AuthLegalEntity getAppAuthLegal(BuildContext context) {
  final l10n = context.l10n;
  final isPortuguese = Localizations.localeOf(context).languageCode == 'pt';

  return AuthLegalEntity(
    agreementNotice: l10n.by_continuing_you_agree_to,
    documents: [
      AuthLegalDocumentEntity(
        id: 'terms-of-service',
        title: l10n.terms_of_service,
        content: AuthLegalContentEntity.markdownAsset(
          isPortuguese
              ? AppAssetsLegal.termsOfServicePtMd
              : AppAssetsLegal.termsOfServiceEnMd,
        ),
      ),
      AuthLegalDocumentEntity(
        id: 'privacy-policy',
        title: l10n.privacy_policy,
        content: AuthLegalContentEntity.markdownAsset(
          isPortuguese
              ? AppAssetsLegal.privacyPolicyPtMd
              : AppAssetsLegal.privacyPolicyEnMd,
        ),
      ),
    ],
    onOpenDocumentPage: (documentId) {
      context.pushRoute(LegalDocumentRoute(documentId: documentId));
    },
    thisDocumentIsNotAvailableYet: l10n.this_document_is_not_available_yet,
    itOpenedInYourBrowser: l10n.it_opened_in_your_browser,
    openAgain: l10n.open_again,
  );
}
