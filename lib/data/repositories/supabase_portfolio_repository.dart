import 'dart:async';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/case_category.dart';
import '../../domain/entities/clinical_case.dart';
import '../../domain/entities/doctor_profile.dart';
import '../../domain/entities/site_settings.dart';
import '../../domain/repositories/portfolio_repository.dart';

/// Production Supabase repository enforcing strict separation between
/// published public tables (`published_*`) and private admin draft tables (`case_drafts`).
/// Never silently falls back to mock data when a Supabase request fails.
class SupabasePortfolioRepository implements PortfolioRepository {
  final SupabaseClient _client;
  final StreamController<void> _publicChangeController = StreamController<void>.broadcast();

  SupabasePortfolioRepository(this._client);

  @override
  bool get isCloudConnected => true;

  @override
  Stream<void> get onPublicContentChanged => _publicChangeController.stream;

  void _notifyPublic() {
    if (!_publicChangeController.isClosed) {
      _publicChangeController.add(null);
    }
  }

  String _publicUrl(String? storagePath) {
    if (storagePath == null || storagePath.isEmpty) return '';
    if (storagePath.startsWith('http') || storagePath.startsWith('assets/')) {
      return storagePath;
    }
    return _client.storage.from('portfolio-public').getPublicUrl(storagePath);
  }

  @override
  Future<PublicPortfolioBundle> loadPublicPortfolio() async {
    final results = await Future.wait([
      _client.from('doctor_profile').select().eq('id', 1).single(),
      _client.from('doctor_credentials').select().eq('is_published', true).order('sort_order', ascending: true),
      _client.from('site_settings').select().eq('id', 1).single(),
      _client.from('site_sections').select().eq('is_visible', true).order('sort_order', ascending: true),
      _client.from('case_categories').select().eq('is_published', true).eq('is_archived', false).order('sort_order', ascending: true),
      _client.from('services').select().eq('is_published', true).eq('is_archived', false).order('sort_order', ascending: true),
      _client.from('published_cases').select().order('display_order', ascending: true),
      _client.from('published_case_stages').select().order('stage_order', ascending: true),
      _client.from('published_case_media').select().order('sort_order', ascending: true),
      _client.from('faqs').select().eq('is_published', true).order('sort_order', ascending: true),
    ]);

    final profileRow = results[0] as Map<String, dynamic>;
    final credRows = (results[1] as List).cast<Map<String, dynamic>>();
    final settingsRow = results[2] as Map<String, dynamic>;
    final sectionRows = (results[3] as List).cast<Map<String, dynamic>>();
    final catRows = (results[4] as List).cast<Map<String, dynamic>>();
    final srvRows = (results[5] as List).cast<Map<String, dynamic>>();
    final caseRows = (results[6] as List).cast<Map<String, dynamic>>();
    final stageRows = (results[7] as List).cast<Map<String, dynamic>>();
    final mediaRows = (results[8] as List).cast<Map<String, dynamic>>();
    final faqRows = (results[9] as List).cast<Map<String, dynamic>>();

    final stagesByCase = <String, List<CaseStage>>{};
    for (final s in stageRows) {
      final cid = s['case_id'] as String;
      stagesByCase.putIfAbsent(cid, () => []).add(
            CaseStage(
              id: s['id'] as String,
              order: (s['stage_order'] as num?)?.toInt() ?? 0,
              titleEn: s['title_en'] as String? ?? '',
              titleAr: s['title_ar'] as String? ?? '',
              notesEn: s['notes_en'] as String? ?? '',
              notesAr: s['notes_ar'] as String? ?? '',
            ),
          );
    }

    final mediaByCase = <String, List<CaseMediaItem>>{};
    for (final m in mediaRows) {
      final cid = m['case_id'] as String;
      mediaByCase.putIfAbsent(cid, () => []).add(
            CaseMediaItem(
              id: m['id'] as String,
              mediaAssetId: m['id'] as String,
              pathOrUrl: _publicUrl(m['public_storage_path'] as String?),
              mediaType: _parseMediaType(m['media_type'] as String?),
              stageLabelEn: m['stage_label_en'] as String? ?? '',
              stageLabelAr: m['stage_label_ar'] as String? ?? '',
              captionEn: m['caption_en'] as String? ?? '',
              captionAr: m['caption_ar'] as String? ?? '',
              sortOrder: (m['sort_order'] as num?)?.toInt() ?? 0,
            ),
          );
    }

    return PublicPortfolioBundle(
      profile: _mapProfile(profileRow, credRows),
      settings: _mapSettings(settingsRow),
      visibleSections: sectionRows.map(_mapSection).toList(),
      categories: catRows.map(_mapCategory).toList(),
      services: srvRows.map(_mapService).toList(),
      publishedCases: caseRows.map((row) {
        final id = row['id'] as String;
        final caseMedia = mediaByCase[id] ?? const <CaseMediaItem>[];
        final coverPath = _publicUrl(row['cover_public_path'] as String?);
        final clinicalPhotos = caseMedia
            .where((m) => m.mediaType == ClinicalMediaType.clinicalPhoto)
            .toList();
        final isComparable =
            clinicalPhotos.length >= 2 && coverPath == clinicalPhotos.last.pathOrUrl;
        return ClinicalCase(
          id: id,
          slug: row['slug'] as String,
          categoryId: row['category_id'] as String,
          status: CaseStatus.published,
          titleEn: row['title_en'] as String? ?? '',
          titleAr: row['title_ar'] as String? ?? '',
          patientSummaryEn: row['patient_summary_en'] as String? ?? '',
          patientSummaryAr: row['patient_summary_ar'] as String? ?? '',
          clinicalDescriptionEn: row['clinical_description_en'] as String? ?? '',
          clinicalDescriptionAr: row['clinical_description_ar'] as String? ?? '',
          presentingComplaintEn: row['presenting_complaint_en'] as String? ?? '',
          presentingComplaintAr: row['presenting_complaint_ar'] as String? ?? '',
          materialsEn: row['materials_en'] as String? ?? '',
          materialsAr: row['materials_ar'] as String? ?? '',
          followUpEn: row['follow_up_en'] as String? ?? '',
          followUpAr: row['follow_up_ar'] as String? ?? '',
          tags: (row['tags'] as List?)?.cast<String>() ?? const [],
          coverImagePath: coverPath,
          beforeComparePath: isComparable ? clinicalPhotos.first.pathOrUrl : null,
          afterComparePath: isComparable ? clinicalPhotos.last.pathOrUrl : null,
          stages: stagesByCase[id] ?? const [],
          media: caseMedia,
          isFeatured: row['is_featured'] as bool? ?? false,
          displayOrder: (row['display_order'] as num?)?.toInt() ?? 0,
          piiCleared: true,
          permissionConfirmed: true,
          publishedRevision: (row['revision'] as num?)?.toInt() ?? 1,
          updatedAt: DateTime.tryParse(row['published_at'] as String? ?? '') ?? DateTime.now(),
        );
      }).toList(),
      publishedFaqs: faqRows.map(_mapFaq).toList(),
    );
  }

  @override
  Future<ClinicalCase?> getPublishedCaseBySlug(String slug) async {
    final bundle = await loadPublicPortfolio();
    for (final c in bundle.publishedCases) {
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
    await _client.rpc(
      'submit_public_inquiry',
      params: {
        'p_sender_name': senderName,
        'p_contact_channel': contactChannel,
        'p_contact_value': contactValue,
        'p_message': message,
        'p_related_case_slug': relatedCaseSlug,
      },
    );
  }

  @override
  Future<AdminWorkspaceBundle> loadAdminWorkspace() async {
    final results = await Future.wait([
      _client.from('doctor_profile').select().eq('id', 1).single(),
      _client.from('doctor_credentials').select().order('sort_order', ascending: true),
      _client.from('site_settings').select().eq('id', 1).single(),
      _client.from('site_sections').select().order('sort_order', ascending: true),
      _client.from('case_categories').select().order('sort_order', ascending: true),
      _client.from('services').select().order('sort_order', ascending: true),
      _client.from('case_drafts').select().order('display_order', ascending: true),
      _client.from('case_stage_drafts').select().order('stage_order', ascending: true),
      _client.from('case_media_drafts').select().order('sort_order', ascending: true),
      _client.from('media_assets').select().order('created_at', ascending: false),
      _client.from('faqs').select().order('sort_order', ascending: true),
      _client.from('inquiries').select().order('created_at', ascending: false),
      _client.from('activity_logs').select().order('created_at', ascending: false).limit(30),
    ]);

    final profileRow = results[0] as Map<String, dynamic>;
    final credRows = (results[1] as List).cast<Map<String, dynamic>>();
    final settingsRow = results[2] as Map<String, dynamic>;
    final sectionRows = (results[3] as List).cast<Map<String, dynamic>>();
    final catRows = (results[4] as List).cast<Map<String, dynamic>>();
    final srvRows = (results[5] as List).cast<Map<String, dynamic>>();
    final draftRows = (results[6] as List).cast<Map<String, dynamic>>();
    final stageRows = (results[7] as List).cast<Map<String, dynamic>>();
    final mediaDraftRows = (results[8] as List).cast<Map<String, dynamic>>();
    final assetRows = (results[9] as List).cast<Map<String, dynamic>>();
    final faqRows = (results[10] as List).cast<Map<String, dynamic>>();
    final inqRows = (results[11] as List).cast<Map<String, dynamic>>();
    final logRows = (results[12] as List).cast<Map<String, dynamic>>();

    final stagesByCase = <String, List<CaseStage>>{};
    for (final s in stageRows) {
      final cid = s['case_id'] as String;
      stagesByCase.putIfAbsent(cid, () => []).add(
            CaseStage(
              id: s['id'] as String,
              order: (s['stage_order'] as num?)?.toInt() ?? 0,
              titleEn: s['title_en'] as String? ?? '',
              titleAr: s['title_ar'] as String? ?? '',
              notesEn: s['notes_en'] as String? ?? '',
              notesAr: s['notes_ar'] as String? ?? '',
            ),
          );
    }

    final assetById = <String, Map<String, dynamic>>{
      for (final a in assetRows) a['id'] as String: a,
    };

    // Resolve signed URLs for private-only assets so unpublished uploads preview cleanly in Admin.
    final signedPrivateUrls = <String, String>{};
    final privateOnlyAssets = assetRows.where((a) {
      final pub = a['public_storage_path'] as String?;
      final priv = a['private_storage_path'] as String?;
      return (pub == null || pub.isEmpty) &&
          priv != null &&
          priv.isNotEmpty &&
          !priv.startsWith('http') &&
          !priv.startsWith('assets/');
    }).toList();
    if (privateOnlyAssets.isNotEmpty) {
      await Future.wait(
        privateOnlyAssets.map((a) async {
          final id = a['id'] as String;
          final priv = a['private_storage_path'] as String;
          try {
            signedPrivateUrls[id] =
                await _client.storage.from('portfolio-private').createSignedUrl(priv, 3600);
          } catch (_) {
            // Keep empty fallback if storage object is missing.
          }
        }),
      );
    }

    String resolveAssetPath(Map<String, dynamic>? asset) {
      if (asset == null) return '';
      final pub = asset['public_storage_path'] as String?;
      if (pub != null && pub.isNotEmpty) return _publicUrl(pub);
      final id = asset['id'] as String?;
      if (id != null && signedPrivateUrls.containsKey(id)) {
        return signedPrivateUrls[id]!;
      }
      final priv = asset['private_storage_path'] as String?;
      if (priv != null && priv.isNotEmpty) return _publicUrl(priv);
      return '';
    }

    final mediaByCase = <String, List<CaseMediaItem>>{};
    for (final m in mediaDraftRows) {
      final cid = m['case_id'] as String;
      final mediaId = m['media_id'] as String;
      final asset = assetById[mediaId];
      mediaByCase.putIfAbsent(cid, () => []).add(
            CaseMediaItem(
              id: m['id'] as String,
              mediaAssetId: mediaId,
              pathOrUrl: resolveAssetPath(asset),
              mediaType: _parseMediaType(m['media_type'] as String?),
              stageLabelEn: m['stage_label_en'] as String? ?? '',
              stageLabelAr: m['stage_label_ar'] as String? ?? '',
              captionEn: m['caption_en'] as String? ?? '',
              captionAr: m['caption_ar'] as String? ?? '',
              sortOrder: (m['sort_order'] as num?)?.toInt() ?? 0,
            ),
          );
    }

    return AdminWorkspaceBundle(
      profile: _mapProfile(profileRow, credRows),
      settings: _mapSettings(settingsRow),
      sections: sectionRows.map(_mapSection).toList(),
      categories: catRows.map(_mapCategory).toList(),
      services: srvRows.map(_mapService).toList(),
      draftCases: draftRows.map((r) {
        final id = r['id'] as String;
        final coverMediaId = r['cover_media_id'] as String?;
        final resolvedCover = coverMediaId != null ? resolveAssetPath(assetById[coverMediaId]) : '';
        return ClinicalCase(
          id: id,
          slug: r['slug'] as String,
          categoryId: r['category_id'] as String,
          status: _parseStatus(r['status'] as String?),
          titleEn: r['title_en'] as String? ?? '',
          titleAr: r['title_ar'] as String? ?? '',
          patientSummaryEn: r['patient_summary_en'] as String? ?? '',
          patientSummaryAr: r['patient_summary_ar'] as String? ?? '',
          clinicalDescriptionEn: r['clinical_description_en'] as String? ?? '',
          clinicalDescriptionAr: r['clinical_description_ar'] as String? ?? '',
          presentingComplaintEn: r['presenting_complaint_en'] as String? ?? '',
          presentingComplaintAr: r['presenting_complaint_ar'] as String? ?? '',
          materialsEn: r['materials_en'] as String? ?? '',
          materialsAr: r['materials_ar'] as String? ?? '',
          followUpEn: r['follow_up_en'] as String? ?? '',
          followUpAr: r['follow_up_ar'] as String? ?? '',
          tags: (r['tags'] as List?)?.cast<String>() ?? const [],
          coverImagePath: resolvedCover.isNotEmpty
              ? resolvedCover
              : (mediaByCase[id]?.firstOrNull?.pathOrUrl ?? ''),
          stages: stagesByCase[id] ?? const [],
          media: mediaByCase[id] ?? const [],
          isFeatured: r['is_featured'] as bool? ?? false,
          displayOrder: (r['display_order'] as num?)?.toInt() ?? 0,
          sourcePdfPages: (r['source_pdf_pages'] as List?)?.map((e) => (e as num).toInt()).toList() ?? const [],
          internalNotes: r['internal_notes'] as String? ?? '',
          piiCleared: r['pii_cleared'] as bool? ?? false,
          permissionConfirmed: r['permission_confirmed'] as bool? ?? false,
          publishedRevision: (r['published_revision'] as num?)?.toInt() ?? 0,
          updatedAt: DateTime.tryParse(r['updated_at'] as String? ?? '') ?? DateTime.now(),
        );
      }).toList(),
      mediaLibrary: assetRows
          .map(
            (a) => MediaAssetItem(
              id: a['id'] as String,
              fileName: (a['private_storage_path'] as String? ?? '').split('/').last,
              pathOrUrl: resolveAssetPath(a),
              mimeType: a['mime_type'] as String? ?? 'image/jpeg',
              byteSize: (a['byte_size'] as num?)?.toInt() ?? 0,
              altEn: a['alt_en'] as String? ?? '',
              altAr: a['alt_ar'] as String? ?? '',
              piiCleared: a['pii_cleared'] as bool? ?? false,
              permissionConfirmed: a['permission_confirmed'] as bool? ?? false,
              isPublic: a['visibility'] == 'public',
              uploadedAt: DateTime.tryParse(a['created_at'] as String? ?? '') ?? DateTime.now(),
            ),
          )
          .toList(),
      faqs: faqRows.map(_mapFaq).toList(),
      inquiries: inqRows
          .map(
            (i) => InquiryItem(
              id: i['id'] as String,
              senderName: i['sender_name'] as String? ?? '',
              contactChannel: i['contact_channel'] as String? ?? 'phone',
              contactValue: i['contact_value'] as String? ?? '',
              message: i['message'] as String? ?? '',
              relatedCaseSlug: i['related_case_slug'] as String?,
              status: _parseInquiryStatus(i['status'] as String?),
              internalNote: i['internal_note'] as String? ?? '',
              createdAt: DateTime.tryParse(i['created_at'] as String? ?? '') ?? DateTime.now(),
            ),
          )
          .toList(),
      activityLogs: logRows
          .map(
            (l) => ActivityLogEntry(
              id: l['id'] as String,
              actorName: l['actor_id'] as String? ?? 'Admin',
              entityType: l['entity_type'] as String? ?? '',
              entityId: l['entity_id'] as String? ?? '',
              action: l['action'] as String? ?? '',
              summary: l['summary'] as String? ?? '',
              createdAt: DateTime.tryParse(l['created_at'] as String? ?? '') ?? DateTime.now(),
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> saveDoctorProfile(DoctorProfile profile) async {
    await _client.from('doctor_profile').update({
      'full_name_en': profile.fullNameEn,
      'full_name_ar': profile.fullNameAr,
      'brand_short_en': profile.brandShortEn,
      'brand_short_ar': profile.brandShortAr,
      'headline_en': profile.headlineEn,
      'headline_ar': profile.headlineAr,
      'degree_en': profile.degreeEn,
      'degree_ar': profile.degreeAr,
      'graduation_year': profile.graduationYear,
      'bio_en': profile.bioEn,
      'bio_ar': profile.bioAr,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', 1);
    _notifyPublic();
  }

  @override
  Future<void> saveSiteSettings(SiteSettings settings) async {
    await _client.from('site_settings').update({
      'default_locale': settings.defaultLocale,
      'phone': settings.phone,
      'whatsapp': settings.whatsapp,
      'email': settings.email,
      'instagram_url': settings.instagramUrl,
      'linkedin_url': settings.linkedinUrl,
      'clinic_location_en': settings.clinicLocationEn,
      'clinic_location_ar': settings.clinicLocationAr,
      'clinic_hours_en': settings.clinicHoursEn,
      'clinic_hours_ar': settings.clinicHoursAr,
      'seo_title_en': settings.seoTitleEn,
      'seo_title_ar': settings.seoTitleAr,
      'seo_description_en': settings.seoDescriptionEn,
      'seo_description_ar': settings.seoDescriptionAr,
      'enable_inquiries': settings.enableInquiries,
      'enable_pdf_download': settings.enablePdfDownload,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', 1);
    _notifyPublic();
  }

  @override
  Future<void> saveSiteSections(List<SiteSection> sections) async {
    for (final s in sections) {
      await _client.from('site_sections').upsert({
        'section_key': s.key,
        'title_en': s.titleEn,
        'title_ar': s.titleAr,
        'subtitle_en': s.subtitleEn,
        'subtitle_ar': s.subtitleAr,
        'sort_order': s.sortOrder,
        'is_visible': s.isVisible,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'section_key');
    }
    _notifyPublic();
  }

  @override
  Future<void> saveCategory(CaseCategory category) async {
    await _client.from('case_categories').upsert({
      if (category.id.isNotEmpty) 'id': category.id,
      'slug': category.slug,
      'name_en': category.nameEn,
      'name_ar': category.nameAr,
      'description_en': category.descriptionEn,
      'description_ar': category.descriptionAr,
      'sort_order': category.sortOrder,
      'is_published': category.isPublished,
      'is_archived': category.isArchived,
    });
    _notifyPublic();
  }

  @override
  Future<void> deleteOrArchiveCategory(String categoryId) async {
    await _client.from('case_categories').delete().eq('id', categoryId);
    _notifyPublic();
  }

  @override
  Future<void> saveService(ClinicalService service) async {
    await _client.from('services').upsert({
      if (service.id.isNotEmpty) 'id': service.id,
      'category_id': service.categoryId,
      'title_en': service.titleEn,
      'title_ar': service.titleAr,
      'description_en': service.descriptionEn,
      'description_ar': service.descriptionAr,
      'icon_key': service.iconKey,
      'sort_order': service.sortOrder,
      'is_published': service.isPublished,
      'is_archived': service.isArchived,
    });
    _notifyPublic();
  }

  @override
  Future<void> deleteService(String serviceId) async {
    await _client.from('services').delete().eq('id', serviceId);
    _notifyPublic();
  }

  @override
  Future<void> saveFaq(FaqItem faq) async {
    await _client.from('faqs').upsert({
      if (faq.id.isNotEmpty) 'id': faq.id,
      'question_en': faq.questionEn,
      'question_ar': faq.questionAr,
      'answer_en': faq.answerEn,
      'answer_ar': faq.answerAr,
      'sort_order': faq.sortOrder,
      'is_published': faq.isPublished,
    });
    _notifyPublic();
  }

  @override
  Future<void> deleteFaq(String faqId) async {
    await _client.from('faqs').delete().eq('id', faqId);
    _notifyPublic();
  }

  @override
  Future<ClinicalCase> saveCaseDraft(ClinicalCase draft) async {
    final payload = {
      if (draft.id.isNotEmpty) 'id': draft.id,
      'slug': draft.slug,
      'category_id': draft.categoryId,
      'title_en': draft.titleEn,
      'title_ar': draft.titleAr,
      'patient_summary_en': draft.patientSummaryEn,
      'patient_summary_ar': draft.patientSummaryAr,
      'clinical_description_en': draft.clinicalDescriptionEn,
      'clinical_description_ar': draft.clinicalDescriptionAr,
      'presenting_complaint_en': draft.presentingComplaintEn,
      'presenting_complaint_ar': draft.presentingComplaintAr,
      'materials_en': draft.materialsEn,
      'materials_ar': draft.materialsAr,
      'follow_up_en': draft.followUpEn,
      'follow_up_ar': draft.followUpAr,
      'tags': draft.tags,
      'is_featured': draft.isFeatured,
      'display_order': draft.displayOrder,
      'source_pdf_pages': draft.sourcePdfPages,
      'internal_notes': draft.internalNotes,
      'pii_cleared': draft.piiCleared,
      'permission_confirmed': draft.permissionConfirmed,
      if (draft.permissionConfirmed) 'permission_confirmed_by': _client.auth.currentUser?.id,
      if (draft.permissionConfirmed) 'permission_confirmed_at': DateTime.now().toIso8601String(),
      if (draft.media.isNotEmpty) 'cover_media_id': draft.media.last.mediaAssetId,
      'updated_by': _client.auth.currentUser?.id,
      'updated_at': DateTime.now().toIso8601String(),
    };
    final row = await _client.from('case_drafts').upsert(payload).select().single();
    final savedId = row['id'] as String;

    await _client.from('case_stage_drafts').delete().eq('case_id', savedId);
    if (draft.stages.isNotEmpty) {
      await _client.from('case_stage_drafts').insert(
            draft.stages
                .map(
                  (s) => {
                    'case_id': savedId,
                    'stage_order': s.order,
                    'title_en': s.titleEn,
                    'title_ar': s.titleAr,
                    'notes_en': s.notesEn,
                    'notes_ar': s.notesAr,
                  },
                )
                .toList(),
          );
    }

    await _client.from('case_media_drafts').delete().eq('case_id', savedId);
    if (draft.media.isNotEmpty) {
      await _client.from('case_media_drafts').insert(
            draft.media
                .map(
                  (m) => {
                    'case_id': savedId,
                    'media_id': m.mediaAssetId,
                    'media_type': _serializeMediaType(m.mediaType),
                    'stage_label_en': m.stageLabelEn,
                    'stage_label_ar': m.stageLabelAr,
                    'caption_en': m.captionEn,
                    'caption_ar': m.captionAr,
                    'sort_order': m.sortOrder,
                  },
                )
                .toList(),
          );
    }

    return draft.copyWith(id: savedId, updatedAt: DateTime.now());
  }

  @override
  Future<ClinicalCase> duplicateCaseAsDraft(String caseId) async {
    final ws = await loadAdminWorkspace();
    final original = ws.draftCases.firstWhere((c) => c.id == caseId);
    return saveCaseDraft(
      original.copyWith(
        id: '',
        slug: '${original.slug}-copy-${DateTime.now().millisecondsSinceEpoch % 10000}',
        titleEn: '${original.titleEn} (Draft Copy)',
        status: CaseStatus.draft,
        permissionConfirmed: false,
      ),
    );
  }

  @override
  Future<ClinicalCase> publishCase(String caseId) async {
    await _promoteCaseMediaIfConsented(caseId);
    await _client.rpc('publish_case', params: {'p_case_id': caseId});
    _notifyPublic();
    final ws = await loadAdminWorkspace();
    return ws.draftCases.firstWhere((c) => c.id == caseId);
  }

  /// Promotes newly uploaded private media attached to a consented case
  /// into `portfolio-public` so `publish_case` RPC consent/path guards pass.
  Future<void> _promoteCaseMediaIfConsented(String caseId) async {
    final draft = await _client
        .from('case_drafts')
        .select('pii_cleared, permission_confirmed, cover_media_id')
        .eq('id', caseId)
        .maybeSingle();
    if (draft == null) return;
    final piiCleared = draft['pii_cleared'] as bool? ?? false;
    final permissionConfirmed = draft['permission_confirmed'] as bool? ?? false;
    if (!piiCleared || !permissionConfirmed) return;

    final linkedRows = (await _client
            .from('case_media_drafts')
            .select('media_id')
            .eq('case_id', caseId) as List)
        .cast<Map<String, dynamic>>();

    final mediaIds = <String>{
      for (final r in linkedRows)
        if (r['media_id'] is String) r['media_id'] as String,
    };
    final coverId = draft['cover_media_id'] as String?;
    if (coverId != null && coverId.isNotEmpty) {
      mediaIds.add(coverId);
    }
    if (mediaIds.isEmpty) return;

    final assets = (await _client
            .from('media_assets')
            .select()
            .inFilter('id', mediaIds.toList()) as List)
        .cast<Map<String, dynamic>>();

    for (final asset in assets) {
      final assetId = asset['id'] as String;
      final existingPublic = asset['public_storage_path'] as String?;
      final privatePath = asset['private_storage_path'] as String?;
      final assetPii = asset['pii_cleared'] as bool? ?? false;
      final assetPerm = asset['permission_confirmed'] as bool? ?? false;
      final mimeType = asset['mime_type'] as String? ?? 'image/jpeg';

      String? targetPublicPath =
          (existingPublic != null && existingPublic.isNotEmpty) ? existingPublic : null;

      if (targetPublicPath == null && privatePath != null && privatePath.isNotEmpty) {
        if (privatePath.startsWith('assets/') || privatePath.startsWith('http')) {
          targetPublicPath = privatePath;
        } else {
          final bytes = await _client.storage.from('portfolio-private').download(privatePath);
          final promotedPath = 'published/$privatePath';
          await _client.storage.from('portfolio-public').uploadBinary(
                promotedPath,
                bytes,
                fileOptions: FileOptions(contentType: mimeType, upsert: true),
              );
          targetPublicPath = promotedPath;
        }
      }

      if (targetPublicPath != null &&
          (existingPublic != targetPublicPath || !assetPii || !assetPerm)) {
        await _client.from('media_assets').update({
          'public_storage_path': targetPublicPath,
          'pii_cleared': true,
          'permission_confirmed': true,
          'visibility': 'public',
        }).eq('id', assetId);
      }
    }
  }

  @override
  Future<void> unpublishCase(
    String caseId, {
    CaseStatus targetStatus = CaseStatus.archived,
  }) async {
    await _client.rpc(
      'unpublish_case',
      params: {
        'p_case_id': caseId,
        'p_target_status': targetStatus == CaseStatus.draft ? 'draft' : 'archived',
      },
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
    final storagePath = 'uploads/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await _client.storage.from('portfolio-private').uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(contentType: mimeType),
        );
    final row = await _client
        .from('media_assets')
        .insert({
          'private_storage_path': storagePath,
          'mime_type': mimeType,
          'byte_size': bytes.length,
          'alt_en': altEn,
          'alt_ar': altAr,
          'visibility': 'private',
        })
        .select()
        .single();
    return MediaAssetItem(
      id: row['id'] as String,
      fileName: fileName,
      pathOrUrl: storagePath,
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
  }

  @override
  Future<void> deleteMediaAsset(String mediaId) async {
    await _client.from('media_assets').delete().eq('id', mediaId);
  }

  @override
  Future<void> updateInquiryStatus(
    String inquiryId,
    InquiryStatus status,
    String internalNote,
  ) async {
    final statusStr = switch (status) {
      InquiryStatus.newInquiry => 'new',
      InquiryStatus.contacted => 'contacted',
      InquiryStatus.closed => 'closed',
    };
    await _client.from('inquiries').update({
      'status': statusStr,
      'internal_note': internalNote,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', inquiryId);
  }

  DoctorProfile _mapProfile(Map<String, dynamic> row, List<Map<String, dynamic>> creds) {
    return DoctorProfile(
      fullNameEn: row['full_name_en'] as String? ?? '',
      fullNameAr: row['full_name_ar'] as String? ?? '',
      brandShortEn: row['brand_short_en'] as String? ?? '',
      brandShortAr: row['brand_short_ar'] as String? ?? '',
      headlineEn: row['headline_en'] as String? ?? '',
      headlineAr: row['headline_ar'] as String? ?? '',
      degreeEn: row['degree_en'] as String? ?? '',
      degreeAr: row['degree_ar'] as String? ?? '',
      graduationYear: (row['graduation_year'] as num?)?.toInt() ?? 2025,
      bioEn: row['bio_en'] as String? ?? '',
      bioAr: row['bio_ar'] as String? ?? '',
      portraitPath: 'assets/clinical/doctor_portrait.jpg',
      graduationPhotoPath: 'assets/clinical/doctor_graduation.jpg',
      clinicalActionPhotoPath: 'assets/clinical/doctor_clinical_bw.jpg',
      credentials: creds
          .map(
            (c) => DoctorCredential(
              id: c['id'] as String,
              type: _parseCredentialType(c['credential_type'] as String?),
              titleEn: c['title_en'] as String? ?? '',
              titleAr: c['title_ar'] as String? ?? '',
              subtitleEn: c['subtitle_en'] as String? ?? '',
              subtitleAr: c['subtitle_ar'] as String? ?? '',
              periodEn: c['period_label_en'] as String? ?? '',
              periodAr: c['period_label_ar'] as String? ?? '',
              sortOrder: (c['sort_order'] as num?)?.toInt() ?? 0,
              isPublished: c['is_published'] as bool? ?? true,
            ),
          )
          .toList(),
    );
  }

  SiteSettings _mapSettings(Map<String, dynamic> r) => SiteSettings(
        defaultLocale: r['default_locale'] as String? ?? 'en',
        phone: r['phone'] as String? ?? '',
        whatsapp: r['whatsapp'] as String? ?? '',
        email: r['email'] as String? ?? '',
        instagramUrl: r['instagram_url'] as String? ?? '',
        linkedinUrl: r['linkedin_url'] as String? ?? '',
        clinicLocationEn: r['clinic_location_en'] as String? ?? '',
        clinicLocationAr: r['clinic_location_ar'] as String? ?? '',
        clinicHoursEn: r['clinic_hours_en'] as String? ?? '',
        clinicHoursAr: r['clinic_hours_ar'] as String? ?? '',
        seoTitleEn: r['seo_title_en'] as String? ?? '',
        seoTitleAr: r['seo_title_ar'] as String? ?? '',
        seoDescriptionEn: r['seo_description_en'] as String? ?? '',
        seoDescriptionAr: r['seo_description_ar'] as String? ?? '',
        enableInquiries: r['enable_inquiries'] as bool? ?? true,
        enablePdfDownload: r['enable_pdf_download'] as bool? ?? false,
      );

  SiteSection _mapSection(Map<String, dynamic> r) => SiteSection(
        key: r['section_key'] as String? ?? '',
        titleEn: r['title_en'] as String? ?? '',
        titleAr: r['title_ar'] as String? ?? '',
        subtitleEn: r['subtitle_en'] as String? ?? '',
        subtitleAr: r['subtitle_ar'] as String? ?? '',
        sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
        isVisible: r['is_visible'] as bool? ?? true,
      );

  CaseCategory _mapCategory(Map<String, dynamic> r) => CaseCategory(
        id: r['id'] as String,
        slug: r['slug'] as String? ?? '',
        nameEn: r['name_en'] as String? ?? '',
        nameAr: r['name_ar'] as String? ?? '',
        descriptionEn: r['description_en'] as String? ?? '',
        descriptionAr: r['description_ar'] as String? ?? '',
        sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
        isPublished: r['is_published'] as bool? ?? true,
        isArchived: r['is_archived'] as bool? ?? false,
      );

  ClinicalService _mapService(Map<String, dynamic> r) => ClinicalService(
        id: r['id'] as String,
        categoryId: r['category_id'] as String?,
        titleEn: r['title_en'] as String? ?? '',
        titleAr: r['title_ar'] as String? ?? '',
        descriptionEn: r['description_en'] as String? ?? '',
        descriptionAr: r['description_ar'] as String? ?? '',
        iconKey: r['icon_key'] as String? ?? 'medical_services',
        sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
        isPublished: r['is_published'] as bool? ?? true,
        isArchived: r['is_archived'] as bool? ?? false,
      );

  FaqItem _mapFaq(Map<String, dynamic> r) => FaqItem(
        id: r['id'] as String,
        questionEn: r['question_en'] as String? ?? '',
        questionAr: r['question_ar'] as String? ?? '',
        answerEn: r['answer_en'] as String? ?? '',
        answerAr: r['answer_ar'] as String? ?? '',
        sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
        isPublished: r['is_published'] as bool? ?? true,
      );

  CaseStatus _parseStatus(String? s) => switch (s) {
        'published' => CaseStatus.published,
        'archived' => CaseStatus.archived,
        _ => CaseStatus.draft,
      };

  ClinicalMediaType _parseMediaType(String? s) => switch (s) {
        'radiograph' => ClinicalMediaType.radiograph,
        'cbct' => ClinicalMediaType.cbct,
        'negative_radiograph' => ClinicalMediaType.negativeRadiograph,
        'extracted_tooth' => ClinicalMediaType.extractedTooth,
        _ => ClinicalMediaType.clinicalPhoto,
      };

  String _serializeMediaType(ClinicalMediaType type) => switch (type) {
        ClinicalMediaType.radiograph => 'radiograph',
        ClinicalMediaType.cbct => 'cbct',
        ClinicalMediaType.negativeRadiograph => 'negative_radiograph',
        ClinicalMediaType.extractedTooth => 'extracted_tooth',
        ClinicalMediaType.clinicalPhoto => 'clinical_photo',
      };

  CredentialType _parseCredentialType(String? s) => switch (s) {
        'education' => CredentialType.education,
        'experience' => CredentialType.experience,
        'certification' => CredentialType.certification,
        _ => CredentialType.skill,
      };

  InquiryStatus _parseInquiryStatus(String? s) => switch (s) {
        'contacted' => InquiryStatus.contacted,
        'closed' => InquiryStatus.closed,
        _ => InquiryStatus.newInquiry,
      };
}
