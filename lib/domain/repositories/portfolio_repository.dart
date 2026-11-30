import 'dart:typed_data';
import '../entities/case_category.dart';
import '../entities/clinical_case.dart';
import '../entities/doctor_profile.dart';
import '../entities/site_settings.dart';

/// Public read-only bundle strictly restricted to published/approved content.
class PublicPortfolioBundle {
  final DoctorProfile profile;
  final SiteSettings settings;
  final List<SiteSection> visibleSections;
  final List<CaseCategory> categories;
  final List<ClinicalService> services;
  final List<ClinicalCase> publishedCases;
  final List<FaqItem> publishedFaqs;
  final Map<String, Uint8List> memoryMediaLookup;

  const PublicPortfolioBundle({
    required this.profile,
    required this.settings,
    required this.visibleSections,
    required this.categories,
    required this.services,
    required this.publishedCases,
    required this.publishedFaqs,
    this.memoryMediaLookup = const {},
  });
}

/// Complete administrative bundle including drafts, private media, inquiries, and activity logs.
class AdminWorkspaceBundle {
  final DoctorProfile profile;
  final SiteSettings settings;
  final List<SiteSection> sections;
  final List<CaseCategory> categories;
  final List<ClinicalService> services;
  final List<ClinicalCase> draftCases;
  final List<MediaAssetItem> mediaLibrary;
  final List<FaqItem> faqs;
  final List<InquiryItem> inquiries;
  final List<ActivityLogEntry> activityLogs;

  const AdminWorkspaceBundle({
    required this.profile,
    required this.settings,
    required this.sections,
    required this.categories,
    required this.services,
    required this.draftCases,
    required this.mediaLibrary,
    required this.faqs,
    required this.inquiries,
    required this.activityLogs,
  });
}

abstract class PortfolioRepository {
  bool get isCloudConnected;

  /// Emits whenever published public data changes (so the public portfolio reflects
  /// dashboard publications immediately in the same browser session).
  Stream<void> get onPublicContentChanged;

  // --- Public Website API (Published Content ONLY) ---
  Future<PublicPortfolioBundle> loadPublicPortfolio();
  Future<ClinicalCase?> getPublishedCaseBySlug(String slug);
  Future<void> submitInquiry({
    required String senderName,
    required String contactChannel,
    required String contactValue,
    required String message,
    String? relatedCaseSlug,
  });

  // --- Admin CMS API (Protected) ---
  Future<AdminWorkspaceBundle> loadAdminWorkspace();
  Future<void> saveDoctorProfile(DoctorProfile profile);
  Future<void> saveSiteSettings(SiteSettings settings);
  Future<void> saveSiteSections(List<SiteSection> sections);
  Future<void> saveCategory(CaseCategory category);
  Future<void> deleteOrArchiveCategory(String categoryId);
  Future<void> saveService(ClinicalService service);
  Future<void> deleteService(String serviceId);
  Future<void> saveFaq(FaqItem faq);
  Future<void> deleteFaq(String faqId);

  /// Saves edits to the private draft without exposing incomplete revisions publicly.
  Future<ClinicalCase> saveCaseDraft(ClinicalCase draft);

  /// Duplicates an existing case as a fresh unpublished draft.
  Future<ClinicalCase> duplicateCaseAsDraft(String caseId);

  /// Validates PII clearance & publication consent, then atomically promotes the draft to published.
  Future<ClinicalCase> publishCase(String caseId);

  /// Removes a case from the public website and sets draft status to draft or archived.
  Future<void> unpublishCase(String caseId, {CaseStatus targetStatus = CaseStatus.archived});

  /// Uploads an image asset to the media library (private by default until published).
  Future<MediaAssetItem> uploadMedia({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    required String altEn,
    required String altAr,
  });

  Future<void> deleteMediaAsset(String mediaId);
  Future<void> updateInquiryStatus(String inquiryId, InquiryStatus status, String internalNote);
}
