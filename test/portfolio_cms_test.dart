import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/routing/app_router.dart';
import 'package:portfolio/data/repositories/auth_repository_impl.dart';
import 'package:portfolio/data/repositories/local_portfolio_repository.dart';
import 'package:portfolio/domain/entities/clinical_case.dart';
import 'package:portfolio/domain/entities/site_settings.dart';

void main() {
  group('CMS Publication, Isolation & Security Contracts', () {
    late LocalPortfolioRepository repo;

    setUp(() {
      repo = LocalPortfolioRepository();
    });

    tearDown(() {
      repo.dispose();
    });

    test('Public portfolio excludes draft cases until explicitly published', () async {
      final publicBundle = await repo.loadPublicPortfolio();
      final adminBundle = await repo.loadAdminWorkspace();

      expect(adminBundle.draftCases.length, greaterThan(publicBundle.publishedCases.length));
      for (final c in publicBundle.publishedCases) {
        expect(c.status, CaseStatus.published);
        expect(c.piiCleared, isTrue);
        expect(c.permissionConfirmed, isTrue);
      }
      expect(
        publicBundle.publishedCases.any((c) => c.id == 'case-rest-06-draft'),
        isFalse,
      );
    });

    test('Saving draft edits on a published case does NOT leak to public site', () async {
      final beforePublic = await repo.loadPublicPortfolio();
      final liveCase = beforePublic.publishedCases.first;
      final originalTitle = liveCase.titleEn;

      await repo.saveCaseDraft(
        liveCase.copyWith(titleEn: 'UNPUBLISHED WIP REVISION'),
      );

      final afterDraftPublic = await repo.loadPublicPortfolio();
      final stillLive = afterDraftPublic.publishedCases.firstWhere((c) => c.id == liveCase.id);
      expect(stillLive.titleEn, originalTitle);

      final adminWs = await repo.loadAdminWorkspace();
      final draftRow = adminWs.draftCases.firstWhere((c) => c.id == liveCase.id);
      expect(draftRow.titleEn, 'UNPUBLISHED WIP REVISION');
      expect(draftRow.hasUnpublishedEdits, isTrue);
    });

    test('Publishing blocks cases without consent or bilingual titles, then publishes once valid', () async {
      // case-surg-02-draft lacks both Arabic title and permissionConfirmed
      await expectLater(
        () => repo.publishCase('case-surg-02-draft'),
        throwsA(isA<StateError>()),
      );

      final ws = await repo.loadAdminWorkspace();
      final draft = ws.draftCases.firstWhere((c) => c.id == 'case-surg-02-draft');

      // Confirm consent + PII + Arabic title
      await repo.saveCaseDraft(
        draft.copyWith(
          titleAr: 'خلع ضرس عقل سفلي مطمور وشديد الانحناء',
          patientSummaryAr: 'توثيق حالتي خلع جراحي لضروس عقل سفلية معقدة.',
          piiCleared: true,
          permissionConfirmed: true,
        ),
      );

      var notified = false;
      final sub = repo.onPublicContentChanged.listen((_) => notified = true);

      final published = await repo.publishCase('case-surg-02-draft');
      expect(published.status, CaseStatus.published);
      expect(published.publishedRevision, 1);

      final publicBundle = await repo.loadPublicPortfolio();
      expect(
        publicBundle.publishedCases.any((c) => c.id == 'case-surg-02-draft'),
        isTrue,
      );
      await Future<void>.delayed(Duration.zero);
      expect(notified, isTrue);
      await sub.cancel();

      // Unpublish removes from public site immediately while keeping draft in CMS
      await repo.unpublishCase('case-surg-02-draft', targetStatus: CaseStatus.archived);
      final afterUnpublish = await repo.loadPublicPortfolio();
      expect(
        afterUnpublish.publishedCases.any((c) => c.id == 'case-surg-02-draft'),
        isFalse,
      );
    });

    test('Referenced categories and media assets cannot be accidentally deleted', () async {
      await expectLater(
        () => repo.deleteOrArchiveCategory('cat-restorative'),
        throwsA(isA<StateError>()),
      );

      await expectLater(
        () => repo.deleteMediaAsset('ma-rest01-preop'),
        throwsA(isA<StateError>()),
      );

      // Uploading a new unreferenced asset can be safely deleted
      final uploaded = await repo.uploadMedia(
        fileName: 'temp_check.jpg',
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        mimeType: 'image/jpeg',
        altEn: 'Temp',
        altAr: 'مؤقت',
      );
      expect(uploaded.isPublic, isFalse);
      await repo.deleteMediaAsset(uploaded.id);
    });

    test('Public inquiry flows into admin dashboard and updates status cleanly', () async {
      await repo.submitInquiry(
        senderName: 'Ahmed Hassan',
        contactChannel: 'whatsapp',
        contactValue: '01012345678',
        message: 'Inquiry regarding molar root canal retreatment.',
      );

      final ws = await repo.loadAdminWorkspace();
      expect(ws.inquiries.length, 1);
      expect(ws.inquiries.first.status, InquiryStatus.newInquiry);

      await repo.updateInquiryStatus(
        ws.inquiries.first.id,
        InquiryStatus.contacted,
        'Replied via WhatsApp.',
      );
      final updatedWs = await repo.loadAdminWorkspace();
      expect(updatedWs.inquiries.first.status, InquiryStatus.contacted);
    });

    test('Local preview auth rejects wrong credentials and authenticates valid admin', () async {
      final auth = LocalPreviewAuthRepository();
      expect(auth.currentSession, isNull);

      await expectLater(
        () => auth.signIn(email: 'wrong@example.com', password: 'bad'),
        throwsA(isA<Exception>()),
      );

      final session = await auth.signIn(
        email: LocalPreviewAuthRepository.previewEmail,
        password: LocalPreviewAuthRepository.previewPassword,
      );
      expect(session.isLocalPreview, isTrue);
      expect(auth.currentSession, isNotNull);

      await auth.signOut();
      expect(auth.currentSession, isNull);
    });

    test('Protected admin route guard redirects unauthenticated users and blocks open redirects', () {
      // Public routes are always accessible
      expect(
        AppRouter.evaluateAdminRedirect(uri: Uri.parse('/'), isAuthenticated: false),
        isNull,
      );
      expect(
        AppRouter.evaluateAdminRedirect(uri: Uri.parse('/cases/some-slug'), isAuthenticated: false),
        isNull,
      );

      // Unauthenticated access to /admin redirects to /admin/login
      expect(
        AppRouter.evaluateAdminRedirect(uri: Uri.parse('/admin'), isAuthenticated: false),
        '/admin/login',
      );

      // Unauthenticated deep link preserves safe ?from= target
      expect(
        AppRouter.evaluateAdminRedirect(
          uri: Uri.parse('/admin/cases/case-rest-07'),
          isAuthenticated: false,
        ),
        '/admin/login?from=%2Fadmin%2Fcases%2Fcase-rest-07',
      );

      // Authenticated user on /admin/login returns to safe ?from= target
      expect(
        AppRouter.evaluateAdminRedirect(
          uri: Uri.parse('/admin/login?from=%2Fadmin%2Fcases%2Fcase-rest-07'),
          isAuthenticated: true,
        ),
        '/admin/cases/case-rest-07',
      );

      // Open-redirect attempts fall back safely to /admin
      expect(
        AppRouter.evaluateAdminRedirect(
          uri: Uri.parse('/admin/login?from=https%3A%2F%2Fevil.example'),
          isAuthenticated: true,
        ),
        '/admin',
      );
      expect(
        AppRouter.evaluateAdminRedirect(
          uri: Uri.parse('/admin/login?from=%2F%2Fevil.example'),
          isAuthenticated: true,
        ),
        '/admin',
      );
    });
  });
}
