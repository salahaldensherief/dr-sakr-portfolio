import 'dart:async';
import 'dart:typed_data';
import '../../domain/entities/case_category.dart';
import '../../domain/entities/clinical_case.dart';
import '../../domain/entities/doctor_profile.dart';
import '../../domain/entities/site_settings.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../seed/pdf_seed_data.dart';

/// Local connected repository that powers immediate live testing between the
/// Admin Dashboard and the Public Website when Supabase env vars are not configured.
///
/// Mirrors the exact production Draft vs. Published isolation rules:
/// - `_draftCases` holds private authoring records.
/// - `_publishedCases` holds strictly approved snapshots served to public routes.
/// - Editing a published case saves to `_draftCases` WITHOUT mutating `_publishedCases`
///   until `publishCase()` succeeds after checking PII clearance & patient consent.
class LocalPortfolioRepository implements PortfolioRepository {
  final StreamController<void> _publicChangeController = StreamController<void>.broadcast();

  late DoctorProfile _profile;
  late SiteSettings _settings;
  late List<SiteSection> _sections;
  late List<CaseCategory> _categories;
  late List<ClinicalService> _services;
  late List<FaqItem> _faqs;
  late List<MediaAssetItem> _mediaLibrary;
  final Map<String, Uint8List> _memoryUploads = {};
  final Map<String, ClinicalCase> _draftCases = {};
  final Map<String, ClinicalCase> _publishedCases = {};
  final List<InquiryItem> _inquiries = [];
  final List<ActivityLogEntry> _activityLogs = [];

  int _idCounter = 100;

  LocalPortfolioRepository() {
    _profile = PdfSeedData.initialProfile();
    _settings = PdfSeedData.initialSettings();
    _sections = List<SiteSection>.from(PdfSeedData.initialSections());
    _categories = List<CaseCategory>.from(PdfSeedData.initialCategories());
    _services = List<ClinicalService>.from(PdfSeedData.initialServices());
    _faqs = List<FaqItem>.from(PdfSeedData.initialFaqs());

    final seededCases = PdfSeedData.initialCases();
    for (final c in seededCases) {
      _draftCases[c.id] = c;
      if (c.status == CaseStatus.published && c.piiCleared && c.permissionConfirmed) {
        _publishedCases[c.id] = c;
      }
    }
    _mediaLibrary = PdfSeedData.initialMediaLibrary(seededCases);
    _log(
      entityType: 'system',
      entityId: 'seed',
      action: 'initialize',
      summary: 'Initialized local CMS with curated cases from Muhammad Magdy Sakr PDF portfolio.',
    );
  }

  @override
  bool get isCloudConnected => false;

  @override
  Stream<void> get onPublicContentChanged => _publicChangeController.stream;

  void _notifyPublic() {
    if (!_publicChangeController.isClosed) {
      _publicChangeController.add(null);
    }
  }

  void _log({
    required String entityType,
    required String entityId,
    required String action,
    required String summary,
  }) {
    _activityLogs.insert(
      0,
      ActivityLogEntry(
        id: 'log-${++_idCounter}',
        actorName: 'Dr. Muhammad Magdy Sakr (Admin)',
        entityType: entityType,
        entityId: entityId,
        action: action,
        summary: summary,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<PublicPortfolioBundle> loadPublicPortfolio() async {
    final publishedList = _publishedCases.values.toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    final visibleSections = _sections.where((s) => s.isVisible).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final publicCategories = _categories
        .where((c) => c.isPublished && !c.isArchived)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final publicServices = _services
        .where((s) => s.isPublished && !s.isArchived)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final publicFaqs = _faqs.where((f) => f.isPublished).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return PublicPortfolioBundle(
      profile: _profile.copyWith(
        credentials: _profile.credentials.where((c) => c.isPublished).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
      ),
      settings: _settings,
      visibleSections: visibleSections,
      categories: publicCategories,
      services: publicServices,
      publishedCases: publishedList,
      publishedFaqs: publicFaqs,
      memoryMediaLookup: Map<String, Uint8List>.unmodifiable(_memoryUploads),
    );
  }

  @override
  Future<ClinicalCase?> getPublishedCaseBySlug(String slug) async {
    for (final c in _publishedCases.values) {
      if (c.slug == slug) return c;
    }
    return null;
  }

  @override
  Future<void> submitInquiry({
    required String senderName,
    required String contactChannel,
    required String contactValue,
    required String message,
    String? relatedCaseSlug,
  }) async {
    if (!_settings.enableInquiries) {
      throw StateError('Inquiries are currently disabled.');
    }
    if (senderName.trim().length < 2 ||
        contactValue.trim().length < 5 ||
        message.trim().length < 5) {
      throw ArgumentError('Please provide valid contact details and inquiry message.');
    }
    final item = InquiryItem(
      id: 'inq-${++_idCounter}',
      senderName: senderName.trim(),
      contactChannel: contactChannel,
      contactValue: contactValue.trim(),
      message: message.trim(),
      relatedCaseSlug: relatedCaseSlug,
      createdAt: DateTime.now(),
    );
    _inquiries.insert(0, item);
  }

  @override
  Future<AdminWorkspaceBundle> loadAdminWorkspace() async {
    final drafts = _draftCases.values.toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    final sections = List<SiteSection>.from(_sections)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final categories = List<CaseCategory>.from(_categories)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final services = List<ClinicalService>.from(_services)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final faqs = List<FaqItem>.from(_faqs)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return AdminWorkspaceBundle(
      profile: _profile,
      settings: _settings,
      sections: sections,
      categories: categories,
      services: services,
      draftCases: drafts,
      mediaLibrary: List<MediaAssetItem>.unmodifiable(_mediaLibrary),
      faqs: faqs,
      inquiries: List<InquiryItem>.unmodifiable(_inquiries),
      activityLogs: List<ActivityLogEntry>.unmodifiable(_activityLogs),
    );
  }

  @override
  Future<void> saveDoctorProfile(DoctorProfile profile) async {
    _profile = profile;
    _log(
      entityType: 'doctor_profile',
      entityId: '1',
      action: 'update',
      summary: 'Updated doctor profile and qualifications.',
    );
    _notifyPublic();
  }

  @override
  Future<void> saveSiteSettings(SiteSettings settings) async {
    _settings = settings;
    _log(
      entityType: 'site_settings',
      entityId: '1',
      action: 'update',
      summary: 'Updated contact details, SEO, and site preferences.',
    );
    _notifyPublic();
  }

  @override
  Future<void> saveSiteSections(List<SiteSection> sections) async {
    _sections = List<SiteSection>.from(sections);
    _log(
      entityType: 'site_sections',
      entityId: 'homepage',
      action: 'update',
      summary: 'Updated homepage section order and visibility.',
    );
    _notifyPublic();
  }

  @override
  Future<void> saveCategory(CaseCategory category) async {
    final idx = _categories.indexWhere((c) => c.id == category.id);
    if (idx >= 0) {
      _categories[idx] = category;
    } else {
      _categories.add(category.copyWith(id: 'cat-${++_idCounter}'));
    }
    _log(
      entityType: 'category',
      entityId: category.slug,
      action: idx >= 0 ? 'update' : 'create',
      summary: 'Saved clinical category "${category.nameEn}".',
    );
    _notifyPublic();
  }

  @override
  Future<void> deleteOrArchiveCategory(String categoryId) async {
    final inUse = _draftCases.values.any((c) => c.categoryId == categoryId);
    if (inUse) {
      throw StateError('Category is referenced by existing clinical cases and cannot be deleted.');
    }
    _categories.removeWhere((c) => c.id == categoryId);
    _log(
      entityType: 'category',
      entityId: categoryId,
      action: 'delete',
      summary: 'Deleted unused clinical category.',
    );
    _notifyPublic();
  }

  @override
  Future<void> saveService(ClinicalService service) async {
    final idx = _services.indexWhere((s) => s.id == service.id);
    if (idx >= 0) {
      _services[idx] = service;
    } else {
      _services.add(service.copyWith(id: 'srv-${++_idCounter}'));
    }
    _log(
      entityType: 'service',
      entityId: service.titleEn,
      action: idx >= 0 ? 'update' : 'create',
      summary: 'Saved clinical area "${service.titleEn}".',
    );
    _notifyPublic();
  }

  @override
  Future<void> deleteService(String serviceId) async {
    _services.removeWhere((s) => s.id == serviceId);
    _log(
      entityType: 'service',
      entityId: serviceId,
      action: 'delete',
      summary: 'Removed clinical service item.',
    );
    _notifyPublic();
  }

  @override
  Future<void> saveFaq(FaqItem faq) async {
    final idx = _faqs.indexWhere((f) => f.id == faq.id);
    if (idx >= 0) {
      _faqs[idx] = faq;
    } else {
      _faqs.add(faq.copyWith(id: 'faq-${++_idCounter}'));
    }
    _log(
      entityType: 'faq',
      entityId: faq.id,
      action: idx >= 0 ? 'update' : 'create',
      summary: 'Saved FAQ entry.',
    );
    _notifyPublic();
  }

  @override
  Future<void> deleteFaq(String faqId) async {
    _faqs.removeWhere((f) => f.id == faqId);
    _notifyPublic();
  }

  @override
  Future<ClinicalCase> saveCaseDraft(ClinicalCase draft) async {
    final id = draft.id.isEmpty ? 'case-${++_idCounter}' : draft.id;
    final isCurrentlyPublished = _publishedCases.containsKey(id);
    final sanitizedSlug = draft.slug
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');

    final updated = draft.copyWith(
      id: id,
      slug: sanitizedSlug.isEmpty ? id : sanitizedSlug,
      // Saving draft NEVER alters _publishedCases!
      hasUnpublishedEdits: isCurrentlyPublished,
      updatedAt: DateTime.now(),
    );

    _draftCases[id] = updated;
    _log(
      entityType: 'clinical_case',
      entityId: id,
      action: 'save_draft',
      summary: 'Saved draft changes for "${updated.titleEn}" (live public version unchanged).',
    );
    return updated;
  }

  @override
  Future<ClinicalCase> duplicateCaseAsDraft(String caseId) async {
    final original = _draftCases[caseId];
    if (original == null) {
      throw StateError('Case not found: $caseId');
    }
    final newId = 'case-${++_idCounter}';
    final copy = original.copyWith(
      id: newId,
      slug: '${original.slug}-copy-$_idCounter',
      titleEn: '${original.titleEn} (Draft Copy)',
      titleAr: original.titleAr.isNotEmpty ? '${original.titleAr} (نسخة مسودة)' : '',
      status: CaseStatus.draft,
      isFeatured: false,
      permissionConfirmed: false,
      publishedRevision: 0,
      hasUnpublishedEdits: false,
      updatedAt: DateTime.now(),
    );
    _draftCases[newId] = copy;
    _log(
      entityType: 'clinical_case',
      entityId: newId,
      action: 'duplicate',
      summary: 'Duplicated "${original.titleEn}" as an unpublished draft.',
    );
    return copy;
  }

  @override
  Future<ClinicalCase> publishCase(String caseId) async {
    final draft = _draftCases[caseId];
    if (draft == null) {
      throw StateError('Case draft not found.');
    }
    if (!draft.piiCleared || !draft.permissionConfirmed) {
      throw StateError(
        'Publication blocked: patient publication permission and PII clearance must be confirmed first.',
      );
    }
    if (draft.titleEn.trim().isEmpty || draft.titleAr.trim().isEmpty) {
      throw StateError(
        'Publication blocked: both English and Arabic titles are required.',
      );
    }

    final nextRev = draft.publishedRevision + 1;
    final published = draft.copyWith(
      status: CaseStatus.published,
      publishedRevision: nextRev,
      hasUnpublishedEdits: false,
      updatedAt: DateTime.now(),
    );

    _draftCases[caseId] = published;
    _publishedCases[caseId] = published;

    // Mark referenced media as public
    final referencedIds = published.media.map((m) => m.mediaAssetId).toSet();
    _mediaLibrary = _mediaLibrary
        .map(
          (asset) => referencedIds.contains(asset.id)
              ? asset.copyWith(
                  isPublic: true,
                  piiCleared: true,
                  permissionConfirmed: true,
                )
              : asset,
        )
        .toList();

    _log(
      entityType: 'clinical_case',
      entityId: caseId,
      action: 'publish',
      summary: 'Published revision $nextRev of "${published.titleEn}" to public site.',
    );
    _notifyPublic();
    return published;
  }

  @override
  Future<void> unpublishCase(
    String caseId, {
    CaseStatus targetStatus = CaseStatus.archived,
  }) async {
    final draft = _draftCases[caseId];
    if (draft == null) return;

    _publishedCases.remove(caseId);
    _draftCases[caseId] = draft.copyWith(
      status: targetStatus,
      hasUnpublishedEdits: false,
      updatedAt: DateTime.now(),
    );

    _log(
      entityType: 'clinical_case',
      entityId: caseId,
      action: 'unpublish',
      summary: 'Removed "${draft.titleEn}" from public site (${targetStatus.name}).',
    );
    _notifyPublic();
  }

  @override
  Future<MediaAssetItem> uploadMedia({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    required String altEn,
    required String altAr,
  }) async {
    if (bytes.isEmpty || bytes.length > 15 * 1024 * 1024) {
      throw ArgumentError('File must be between 1 byte and 15 MB.');
    }
    final id = 'ma-upload-${++_idCounter}';
    final virtualPath = 'memory://$id/$fileName';
    _memoryUploads[virtualPath] = bytes;

    final asset = MediaAssetItem(
      id: id,
      fileName: fileName,
      pathOrUrl: virtualPath,
      memoryBytes: bytes,
      mimeType: mimeType,
      byteSize: bytes.length,
      altEn: altEn,
      altAr: altAr,
      piiCleared: false,
      permissionConfirmed: false,
      isPublic: false,
      uploadedAt: DateTime.now(),
    );
    _mediaLibrary.insert(0, asset);
    _log(
      entityType: 'media_asset',
      entityId: id,
      action: 'upload',
      summary: 'Uploaded private media asset "$fileName".',
    );
    return asset;
  }

  @override
  Future<void> deleteMediaAsset(String mediaId) async {
    final asset = _mediaLibrary.where((m) => m.id == mediaId).firstOrNull;
    if (asset == null) return;

    final usedInCases = _draftCases.values.any(
      (c) =>
          c.coverImagePath == asset.pathOrUrl ||
          c.beforeComparePath == asset.pathOrUrl ||
          c.afterComparePath == asset.pathOrUrl ||
          c.media.any((m) => m.mediaAssetId == mediaId || m.pathOrUrl == asset.pathOrUrl),
    );
    final usedInProfile = _profile.portraitPath == asset.pathOrUrl ||
        _profile.graduationPhotoPath == asset.pathOrUrl ||
        _profile.clinicalActionPhotoPath == asset.pathOrUrl;

    if (usedInCases || usedInProfile) {
      throw StateError('Media asset is currently referenced and cannot be deleted.');
    }

    _mediaLibrary.removeWhere((m) => m.id == mediaId);
    _memoryUploads.remove(asset.pathOrUrl);
    _log(
      entityType: 'media_asset',
      entityId: mediaId,
      action: 'delete',
      summary: 'Deleted unreferenced media asset "${asset.fileName}".',
    );
  }

  @override
  Future<void> updateInquiryStatus(
    String inquiryId,
    InquiryStatus status,
    String internalNote,
  ) async {
    final idx = _inquiries.indexWhere((i) => i.id == inquiryId);
    if (idx < 0) return;
    _inquiries[idx] = _inquiries[idx].copyWith(
      status: status,
      internalNote: internalNote,
    );
    _log(
      entityType: 'inquiry',
      entityId: inquiryId,
      action: 'status_update',
      summary: 'Updated inquiry status to ${status.name}.',
    );
  }

  void dispose() {
    _publicChangeController.close();
  }
}
