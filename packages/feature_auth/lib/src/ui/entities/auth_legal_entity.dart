import '../../domain/entities/auth_legal_document_entity.dart';

/// The terms the user agrees to by signing in or creating an account.
/// [onOpenDocumentPage] opens the app's route for a document id, whose page is
/// an `AuthLegalDocumentView`. External links skip it and open the browser.
class AuthLegalEntity {
  const AuthLegalEntity({
    required this.agreementNotice,
    required this.documents,
    required this.onOpenDocumentPage,
    required this.thisDocumentIsNotAvailableYet,
    required this.itOpenedInYourBrowser,
    required this.openAgain,
  });

  final String agreementNotice;
  final List<AuthLegalDocumentEntity> documents;
  final void Function(String documentId) onOpenDocumentPage;
  final String thisDocumentIsNotAvailableYet;
  final String itOpenedInYourBrowser;
  final String openAgain;
}
