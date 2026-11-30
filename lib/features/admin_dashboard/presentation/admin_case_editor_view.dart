import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/clinical_comparison_slider.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/smart_media_image.dart';
import '../../../domain/entities/case_category.dart';
import '../../../domain/entities/clinical_case.dart';
import '../../public_portfolio/presentation/case_detail_screen.dart';
import '../../public_portfolio/presentation/public_portfolio_state.dart';
import 'admin_cubit.dart';
import 'admin_state.dart';

/// Guided, frictionless 4-Tab Clinical Case Editor inspired by modern Dribbble/Behance CMS UX:
/// - Sticky top bar with live status pill, Preview, Save Draft, and Publish always reachable.
/// - 4 clear tabs with live completion indicators (1. Basics, 2. Clinical & Stages, 3. Photos & Compare, 4. Consent & Publish).
/// - Auto-slug helper, live Before/After preview inside the Photos tab, and a clear Publish Readiness Checklist.
class AdminCaseEditorView extends StatefulWidget {
  final String caseId;

  const AdminCaseEditorView({super.key, required this.caseId});

  @override
  State<AdminCaseEditorView> createState() => _AdminCaseEditorViewState();
}

class _AdminCaseEditorViewState extends State<AdminCaseEditorView> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _slugCtrl;
  late TextEditingController _titleEnCtrl;
  late TextEditingController _titleArCtrl;
  late TextEditingController _summaryEnCtrl;
  late TextEditingController _summaryArCtrl;
  late TextEditingController _clinicalEnCtrl;
  late TextEditingController _clinicalArCtrl;
  late TextEditingController _complaintEnCtrl;
  late TextEditingController _complaintArCtrl;
  late TextEditingController _materialsEnCtrl;
  late TextEditingController _materialsArCtrl;
  late TextEditingController _followUpEnCtrl;
  late TextEditingController _followUpArCtrl;
  late TextEditingController _pdfPagesCtrl;
  late TextEditingController _internalNotesCtrl;
  late TextEditingController _orderCtrl;

  int _activeTab = 0;
  String _currentId = '';
  String _categoryId = '';
  bool _isFeatured = false;
  bool _piiCleared = false;
  bool _permissionConfirmed = false;
  CaseStatus _status = CaseStatus.draft;
  String _coverPath = '';
  String? _beforeComparePath;
  String? _afterComparePath;
  List<CaseStage> _stages = [];
  List<CaseMediaItem> _media = [];
  bool _dirty = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _slugCtrl = TextEditingController();
    _titleEnCtrl = TextEditingController();
    _titleArCtrl = TextEditingController();
    _summaryEnCtrl = TextEditingController();
    _summaryArCtrl = TextEditingController();
    _clinicalEnCtrl = TextEditingController();
    _clinicalArCtrl = TextEditingController();
    _complaintEnCtrl = TextEditingController();
    _complaintArCtrl = TextEditingController();
    _materialsEnCtrl = TextEditingController();
    _materialsArCtrl = TextEditingController();
    _followUpEnCtrl = TextEditingController();
    _followUpArCtrl = TextEditingController();
    _pdfPagesCtrl = TextEditingController();
    _internalNotesCtrl = TextEditingController();
    _orderCtrl = TextEditingController(text: '10');
  }

  void _hydrateFromWorkspace(AdminState state) {
    if (_initialized) return;
    final ws = state.workspace;
    if (ws == null) return;

    final existing = widget.caseId == 'new'
        ? null
        : ws.draftCases.where((c) => c.id == widget.caseId).firstOrNull;

    if (existing != null) {
      _currentId = existing.id;
      _categoryId = existing.categoryId;
      _status = existing.status;
      _isFeatured = existing.isFeatured;
      _piiCleared = existing.piiCleared;
      _permissionConfirmed = existing.permissionConfirmed;
      _coverPath = existing.coverImagePath;
      _beforeComparePath = existing.beforeComparePath;
      _afterComparePath = existing.afterComparePath;
      _stages = List<CaseStage>.from(existing.stages);
      _media = List<CaseMediaItem>.from(existing.media);

      _slugCtrl.text = existing.slug;
      _titleEnCtrl.text = existing.titleEn;
      _titleArCtrl.text = existing.titleAr;
      _summaryEnCtrl.text = existing.patientSummaryEn;
      _summaryArCtrl.text = existing.patientSummaryAr;
      _clinicalEnCtrl.text = existing.clinicalDescriptionEn;
      _clinicalArCtrl.text = existing.clinicalDescriptionAr;
      _complaintEnCtrl.text = existing.presentingComplaintEn;
      _complaintArCtrl.text = existing.presentingComplaintAr;
      _materialsEnCtrl.text = existing.materialsEn;
      _materialsArCtrl.text = existing.materialsAr;
      _followUpEnCtrl.text = existing.followUpEn;
      _followUpArCtrl.text = existing.followUpAr;
      _pdfPagesCtrl.text = existing.sourcePdfPages.join(', ');
      _internalNotesCtrl.text = existing.internalNotes;
      _orderCtrl.text = existing.displayOrder.toString();
    } else {
      _currentId = '';
      _categoryId = ws.categories.isNotEmpty ? ws.categories.first.id : '';
      _status = CaseStatus.draft;
      _orderCtrl.text = (ws.draftCases.length + 1).toString();
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _slugCtrl.dispose();
    _titleEnCtrl.dispose();
    _titleArCtrl.dispose();
    _summaryEnCtrl.dispose();
    _summaryArCtrl.dispose();
    _clinicalEnCtrl.dispose();
    _clinicalArCtrl.dispose();
    _complaintEnCtrl.dispose();
    _complaintArCtrl.dispose();
    _materialsEnCtrl.dispose();
    _materialsArCtrl.dispose();
    _followUpEnCtrl.dispose();
    _followUpArCtrl.dispose();
    _pdfPagesCtrl.dispose();
    _internalNotesCtrl.dispose();
    _orderCtrl.dispose();
    super.dispose();
  }

  void _autoGenerateSlug() {
    final generated = _titleEnCtrl.text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    if (generated.isNotEmpty) {
      setState(() {
        _slugCtrl.text = generated;
        _dirty = true;
      });
    }
  }

  ClinicalCase _buildDraftEntity() {
    final pages = _pdfPagesCtrl.text
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .whereType<int>()
        .toList();

    final normalizedStages = _stages
        .asMap()
        .entries
        .map((e) => e.value.copyWith(order: e.key + 1))
        .toList();

    final normalizedMedia = _media
        .asMap()
        .entries
        .map((e) => e.value.copyWith(sortOrder: e.key + 1))
        .toList();

    final cover = _coverPath.isNotEmpty
        ? _coverPath
        : (normalizedMedia.isNotEmpty ? normalizedMedia.first.pathOrUrl : '');

    return ClinicalCase(
      id: _currentId,
      slug: _slugCtrl.text.trim().isNotEmpty
          ? _slugCtrl.text.trim()
          : _titleEnCtrl.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-'),
      categoryId: _categoryId,
      status: _status,
      titleEn: _titleEnCtrl.text.trim(),
      titleAr: _titleArCtrl.text.trim(),
      patientSummaryEn: _summaryEnCtrl.text.trim(),
      patientSummaryAr: _summaryArCtrl.text.trim(),
      clinicalDescriptionEn: _clinicalEnCtrl.text.trim(),
      clinicalDescriptionAr: _clinicalArCtrl.text.trim(),
      presentingComplaintEn: _complaintEnCtrl.text.trim(),
      presentingComplaintAr: _complaintArCtrl.text.trim(),
      materialsEn: _materialsEnCtrl.text.trim(),
      materialsAr: _materialsArCtrl.text.trim(),
      followUpEn: _followUpEnCtrl.text.trim(),
      followUpAr: _followUpArCtrl.text.trim(),
      coverImagePath: cover,
      beforeComparePath: _beforeComparePath,
      afterComparePath: _afterComparePath,
      stages: normalizedStages,
      media: normalizedMedia,
      isFeatured: _isFeatured,
      displayOrder: int.tryParse(_orderCtrl.text.trim()) ?? 0,
      sourcePdfPages: pages,
      internalNotes: _internalNotesCtrl.text.trim(),
      piiCleared: _piiCleared,
      permissionConfirmed: _permissionConfirmed,
      updatedAt: DateTime.now(),
    );
  }

  Future<ClinicalCase?> _saveDraft() async {
    if (_titleEnCtrl.text.trim().isEmpty) {
      setState(() => _activeTab = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).t('validation_required')),
          backgroundColor: AppColors.danger,
        ),
      );
      return null;
    }
    final l10n = AppLocalizations.of(context);
    final saved = await context.read<AdminCubit>().saveCaseDraft(
          _buildDraftEntity(),
          l10n.t('saved_successfully'),
        );
    if (saved != null && mounted) {
      setState(() {
        _currentId = saved.id;
        _slugCtrl.text = saved.slug;
        _dirty = false;
      });
    }
    return saved;
  }

  Future<void> _publish() async {
    final l10n = AppLocalizations.of(context);
    final saved = await _saveDraft();
    if (saved == null || !mounted) return;
    final ok = await context.read<AdminCubit>().publishCase(
          saved.id,
          l10n.t('published_successfully'),
        );
    if (ok && mounted) {
      setState(() {
        _status = CaseStatus.published;
        _dirty = false;
      });
    }
  }

  Future<void> _unpublish() async {
    if (_currentId.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final confirm = await AppConfirmDialog.show(
      context,
      title: l10n.t('unpublish_case'),
      message: l10n.pick(
        'Remove this case from the public website and archive it? Originals remain safely stored in private drafts.',
        'هل تريد إزالة هذه الحالة من الموقع العام وأرشفتها؟ ستظل المسودة والصور محفوظة داخل لوحة التحكم.',
      ),
      isDestructive: true,
    );
    if (!confirm || !mounted) return;
    final ok = await context
        .read<AdminCubit>()
        .unpublishCase(_currentId, l10n.t('unpublished_successfully'));
    if (ok && mounted) {
      setState(() => _status = CaseStatus.archived);
    }
  }

  void _openPreview() {
    final draft = _buildDraftEntity();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => CaseDetailScreen(slug: draft.slug, previewDraft: draft),
      ),
    );
  }

  Future<void> _handleBack() async {
    if (_dirty) {
      final l10n = AppLocalizations.of(context);
      final discard = await AppConfirmDialog.show(
        context,
        title: l10n.t('unsaved_changes_title'),
        message: l10n.t('unsaved_changes_body'),
        confirmLabel: l10n.t('discard'),
        isDestructive: true,
      );
      if (!discard) return;
    }
    if (mounted) context.go('/admin/cases');
  }

  Future<void> _uploadAndAttachImage() async {
    final l10n = AppLocalizations.of(context);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result == null || result.files.isEmpty || !mounted) return;
    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) return;

    final asset = await context.read<AdminCubit>().uploadMedia(
          fileName: file.name,
          bytes: bytes,
          mimeType: 'image/${file.extension ?? 'jpeg'}',
          altEn: _titleEnCtrl.text.trim(),
          altAr: _titleArCtrl.text.trim(),
          successMsg: l10n.t('saved_successfully'),
        );
    if (asset != null && mounted) {
      setState(() {
        _media.add(
          CaseMediaItem(
            id: 'cm-${DateTime.now().millisecondsSinceEpoch}',
            mediaAssetId: asset.id,
            pathOrUrl: asset.pathOrUrl,
            mediaType: ClinicalMediaType.clinicalPhoto,
            stageLabelEn: file.name,
            stageLabelAr: file.name,
            sortOrder: _media.length + 1,
          ),
        );
        if (_coverPath.isEmpty) _coverPath = asset.pathOrUrl;
        _dirty = true;
      });
    }
  }

  Future<void> _pickExistingMedia(AdminState state) async {
    final ws = state.workspace;
    if (ws == null) return;
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).t('admin_nav_media')),
        content: SizedBox(
          width: 560,
          height: 400,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: ws.mediaLibrary.length,
            itemBuilder: (_, idx) {
              final asset = ws.mediaLibrary[idx];
              return InkWell(
                onTap: () => Navigator.of(ctx).pop(asset.id),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SmartMediaImage(
                    pathOrUrl: asset.pathOrUrl,
                    memoryBytes: asset.memoryBytes,
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    final asset = ws.mediaLibrary.where((m) => m.id == chosen).firstOrNull;
    if (asset == null) return;
    setState(() {
      _media.add(
        CaseMediaItem(
          id: 'cm-${DateTime.now().millisecondsSinceEpoch}',
          mediaAssetId: asset.id,
          pathOrUrl: asset.pathOrUrl,
          mediaType: ClinicalMediaType.clinicalPhoto,
          stageLabelEn: asset.fileName,
          sortOrder: _media.length + 1,
        ),
      );
      if (_coverPath.isEmpty) _coverPath = asset.pathOrUrl;
      _dirty = true;
    });
  }

  void _addOrEditStage({int? index}) {
    final l10n = AppLocalizations.of(context);
    final existing = index != null ? _stages[index] : null;
    final tEn = TextEditingController(text: existing?.titleEn ?? '');
    final tAr = TextEditingController(text: existing?.titleAr ?? '');
    final nEn = TextEditingController(text: existing?.notesEn ?? '');
    final nAr = TextEditingController(text: existing?.notesAr ?? '');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('add_stage')),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: tEn, decoration: InputDecoration(labelText: l10n.t('title_en'))),
                const SizedBox(height: 12),
                TextField(controller: tAr, textDirection: TextDirection.rtl, decoration: InputDecoration(labelText: l10n.t('title_ar'))),
                const SizedBox(height: 12),
                TextField(controller: nEn, maxLines: 2, decoration: InputDecoration(labelText: l10n.t('clinical_en'))),
                const SizedBox(height: 12),
                TextField(controller: nAr, maxLines: 2, textDirection: TextDirection.rtl, decoration: InputDecoration(labelText: l10n.t('clinical_ar'))),
              ],
            ),
          ),
        ),
        actions: [
          AppButton(
            label: l10n.t('cancel'),
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          AppButton(
            label: l10n.t('save'),
            onPressed: () {
              if (tEn.text.trim().isEmpty) return;
              final item = CaseStage(
                id: existing?.id ?? 'stg-${DateTime.now().millisecondsSinceEpoch}',
                order: index != null ? index + 1 : _stages.length + 1,
                titleEn: tEn.text.trim(),
                titleAr: tAr.text.trim(),
                notesEn: nEn.text.trim(),
                notesAr: nAr.text.trim(),
              );
              setState(() {
                if (index != null) {
                  _stages[index] = item;
                } else {
                  _stages.add(item);
                }
                _dirty = true;
              });
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final ws = state.workspace;
        if (ws == null) return const Center(child: CircularProgressIndicator());
        _hydrateFromWorkspace(state);

        final isSaving = state.saveStatus == RequestStatus.loading;
        final memMap = {
          for (final m in ws.mediaLibrary)
            if (m.memoryBytes != null) m.pathOrUrl: m.memoryBytes!,
        };

        final basicsReady = _titleEnCtrl.text.trim().isNotEmpty && _titleArCtrl.text.trim().isNotEmpty;
        final consentReady = _piiCleared && _permissionConfirmed;
        final canPublish = basicsReady && consentReady;

        final isCompact = ResponsiveLayout.isCompact(context);
        final isMedium = ResponsiveLayout.isMedium(context);

        return PopScope(
          canPop: !_dirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _handleBack();
          },
          child: Form(
            key: _formKey,
            onChanged: () {
              if (!_dirty) setState(() => _dirty = true);
            },
            child: Column(
              children: [
                // Sticky Persistent Editor Header Bar (compact on mobile to maximize form space!)
                Container(
                  width: double.infinity,
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: ResponsiveLayout.horizontalPadding(context),
                    vertical: isCompact ? 8 : 12,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: l10n.t('back'),
                            icon: const Icon(Icons.arrow_back, color: AppColors.navy),
                            onPressed: _handleBack,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _currentId.isEmpty ? l10n.t('new_case') : l10n.t('edit_case'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.navy,
                                    fontSize: isCompact ? 16 : 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Row(
                                  children: [
                                    _statusPill(l10n, _status),
                                    if (_dirty) ...[
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          '• ${l10n.pick('Unsaved edits', 'تعديلات غير محفوظة')}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.warning,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (isCompact)
                            IconButton.outlined(
                              tooltip: l10n.t('preview_case'),
                              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                              onPressed: _openPreview,
                              icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.navy),
                            )
                          else
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                AppButton(
                                  label: l10n.t('preview_case'),
                                  variant: AppButtonVariant.outlined,
                                  icon: Icons.visibility_outlined,
                                  onPressed: _openPreview,
                                ),
                                AppButton(
                                  label: l10n.t('save_draft'),
                                  variant: AppButtonVariant.secondary,
                                  icon: Icons.save_outlined,
                                  isLoading: isSaving,
                                  onPressed: _saveDraft,
                                ),
                                AppButton(
                                  label: l10n.t('publish_case'),
                                  icon: Icons.publish_outlined,
                                  isLoading: isSaving,
                                  onPressed: canPublish ? _publish : () => setState(() => _activeTab = 3),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Guided 4-Tab Bar with concise labels on tablet/mobile so all tabs fit cleanly
                Container(
                  width: double.infinity,
                  color: AppColors.surface,
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: ResponsiveLayout.horizontalPadding(context),
                    vertical: 8,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _tabButton(
                              index: 0,
                              icon: Icons.title,
                              label: (isCompact || isMedium)
                                  ? l10n.pick('1. Basics', '1. الأساسيات')
                                  : l10n.pick('1. Basics', '1. البيانات الأساسية'),
                              ready: basicsReady,
                            ),
                            const SizedBox(width: 8),
                            _tabButton(
                              index: 1,
                              icon: Icons.format_list_numbered,
                              label: (isCompact || isMedium)
                                  ? l10n.pick('2. Stages', '2. المراحل')
                                  : l10n.pick('2. Clinical & Stages', '2. التفاصيل والمراحل'),
                              badgeText: '${_stages.length}',
                            ),
                            const SizedBox(width: 8),
                            _tabButton(
                              index: 2,
                              icon: Icons.photo_library_outlined,
                              label: (isCompact || isMedium)
                                  ? l10n.pick('3. Photos', '3. الصور')
                                  : l10n.pick('3. Photos & Compare', '3. الصور والمقارنة'),
                              badgeText: '${_media.length}',
                            ),
                            const SizedBox(width: 8),
                            _tabButton(
                              index: 3,
                              icon: Icons.verified_user_outlined,
                              label: (isCompact || isMedium)
                                  ? l10n.pick('4. Publish', '4. النشر')
                                  : l10n.pick('4. Consent & Publish', '4. الإذن والنشر'),
                              ready: consentReady,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),

                // Active Tab Body with smooth AnimatedSwitcher
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.all(ResponsiveLayout.horizontalPadding(context)),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1080),
                        child: AnimatedSwitcher(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          child: KeyedSubtree(
                            key: ValueKey<int>(_activeTab),
                            child: switch (_activeTab) {
                              0 => _buildBasicsTab(l10n, ws.categories),
                              1 => _buildClinicalStagesTab(l10n),
                              2 => _buildMediaCompareTab(l10n, state, memMap),
                              _ => _buildConsentPublishTab(l10n, basicsReady, consentReady, isSaving),
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Thumb-friendly Sticky Bottom Action Bar on Compact Mobile screens!
                if (isCompact)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: l10n.t('save_draft'),
                              variant: AppButtonVariant.secondary,
                              icon: Icons.save_outlined,
                              isLoading: isSaving,
                              onPressed: _saveDraft,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppButton(
                              label: l10n.pick('Publish', 'نشر'),
                              icon: Icons.publish_outlined,
                              isLoading: isSaving,
                              onPressed: canPublish ? _publish : () => setState(() => _activeTab = 3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tabButton({
    required int index,
    required IconData icon,
    required String label,
    bool? ready,
    String? badgeText,
  }) {
    final active = _activeTab == index;
    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.navy : AppColors.background,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: active ? AppColors.navy : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: active ? AppColors.sandLight : AppColors.navy),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : AppColors.navy,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            if (badgeText != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: active ? Colors.white24 : AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: active ? Colors.white : AppColors.navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            if (ready != null) ...[
              const SizedBox(width: 6),
              Icon(
                ready ? Icons.check_circle : Icons.error_outline,
                size: 15,
                color: ready
                    ? (active ? AppColors.sandLight : AppColors.success)
                    : AppColors.warning,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBasicsTab(AppLocalizations l10n, List<CaseCategory> categories) {
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _responsiveTwoCol(
              TextFormField(
                controller: _titleEnCtrl,
                decoration: InputDecoration(labelText: l10n.t('title_en')),
              ),
              TextFormField(
                controller: _titleArCtrl,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(labelText: l10n.t('title_ar')),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _responsiveTwoCol(
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _slugCtrl,
                      decoration: InputDecoration(labelText: l10n.t('slug_label')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: l10n.pick('Auto-generate from title', 'توليد تلقائي من العنوان'),
                    onPressed: _autoGenerateSlug,
                    icon: const Icon(Icons.auto_fix_high, size: 18),
                  ),
                ],
              ),
              DropdownButtonFormField<String>(
                initialValue: categories.any((c) => c.id == _categoryId)
                    ? _categoryId
                    : (categories.isNotEmpty ? categories.first.id : null),
                decoration: InputDecoration(labelText: l10n.t('category_label')),
                items: categories
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(l10n.pick(c.nameEn, c.nameAr)),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() {
                  _categoryId = v ?? _categoryId;
                  _dirty = true;
                }),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _responsiveTwoCol(
              TextFormField(
                controller: _summaryEnCtrl,
                maxLines: 3,
                decoration: InputDecoration(labelText: l10n.t('summary_en')),
              ),
              TextFormField(
                controller: _summaryArCtrl,
                maxLines: 3,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(labelText: l10n.t('summary_ar')),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _responsiveTwoCol(
              SwitchListTile(
                contentPadding: EdgeInsetsDirectional.zero,
                value: _isFeatured,
                title: Text(l10n.t('featured_case')),
                onChanged: (v) => setState(() {
                  _isFeatured = v;
                  _dirty = true;
                }),
              ),
              TextFormField(
                controller: _orderCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.t('display_order')),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppButton(
                label: l10n.pick('Next: Clinical & Stages', 'التالي: التفاصيل والمراحل'),
                icon: Icons.arrow_forward,
                onPressed: () => setState(() => _activeTab = 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClinicalStagesTab(AppLocalizations l10n) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _responsiveTwoCol(
                  TextFormField(
                    controller: _complaintEnCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: l10n.t('complaint_en')),
                  ),
                  TextFormField(
                    controller: _complaintArCtrl,
                    maxLines: 2,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(labelText: l10n.t('complaint_ar')),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _responsiveTwoCol(
                  TextFormField(
                    controller: _clinicalEnCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(labelText: l10n.t('clinical_en')),
                  ),
                  TextFormField(
                    controller: _clinicalArCtrl,
                    maxLines: 4,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(labelText: l10n.t('clinical_ar')),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _responsiveTwoCol(
                  TextFormField(
                    controller: _materialsEnCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: l10n.t('materials_en')),
                  ),
                  TextFormField(
                    controller: _materialsArCtrl,
                    maxLines: 2,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(labelText: l10n.t('materials_ar')),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.t('treatment_stages'),
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    AppButton(
                      label: l10n.t('add_stage'),
                      variant: AppButtonVariant.secondary,
                      icon: Icons.add,
                      onPressed: () => _addOrEditStage(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (_stages.isEmpty)
                  Text(
                    l10n.pick('No treatment stages added yet.', 'لم تتم إضافة مراحل علاجية بعد.'),
                    style: const TextStyle(color: AppColors.textMuted),
                  )
                else
                  ..._stages.asMap().entries.map((entry) {
                    final i = entry.key;
                    final s = entry.value;
                    return ListTile(
                      contentPadding: EdgeInsetsDirectional.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.sandSoft,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      title: Text(
                        l10n.pick(s.titleEn, s.titleAr),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(l10n.pick(s.notesEn, s.notesAr)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: l10n.t('move_up'),
                            onPressed: i > 0
                                ? () => setState(() {
                                      final item = _stages.removeAt(i);
                                      _stages.insert(i - 1, item);
                                      _dirty = true;
                                    })
                                : null,
                            icon: const Icon(Icons.arrow_upward, size: 18),
                          ),
                          IconButton(
                            tooltip: l10n.t('move_down'),
                            onPressed: i < _stages.length - 1
                                ? () => setState(() {
                                      final item = _stages.removeAt(i);
                                      _stages.insert(i + 1, item);
                                      _dirty = true;
                                    })
                                : null,
                            icon: const Icon(Icons.arrow_downward, size: 18),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            onPressed: () => _addOrEditStage(index: i),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 18),
                            onPressed: () => setState(() {
                              _stages.removeAt(i);
                              _dirty = true;
                            }),
                          ),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppButton(
                    label: l10n.pick('Next: Photos & Compare', 'التالي: الصور والمقارنة'),
                    icon: Icons.arrow_forward,
                    onPressed: () => setState(() => _activeTab = 2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMediaCompareTab(
    AppLocalizations l10n,
    AdminState state,
    Map<String, Uint8List> memMap,
  ) {
    final hasPair = _beforeComparePath != null &&
        _beforeComparePath!.isNotEmpty &&
        _afterComparePath != null &&
        _afterComparePath!.isNotEmpty;

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    Text(
                      l10n.t('clinical_gallery'),
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Wrap(
                      spacing: AppSpacing.xs,
                      children: [
                        AppButton(
                          label: l10n.t('upload_media'),
                          variant: AppButtonVariant.secondary,
                          icon: Icons.upload_file_outlined,
                          onPressed: _uploadAndAttachImage,
                        ),
                        AppButton(
                          label: l10n.t('add_media'),
                          variant: AppButtonVariant.outlined,
                          icon: Icons.photo_library_outlined,
                          onPressed: () => _pickExistingMedia(state),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ..._media.asMap().entries.map((entry) {
                  final i = entry.key;
                  final m = entry.value;
                  final isCover = _coverPath == m.pathOrUrl;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
                    child: Container(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        border: Border.all(
                          color: isCover ? AppColors.navy : AppColors.border,
                          width: isCover ? 1.8 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: SizedBox(
                              width: 80,
                              height: 60,
                              child: SmartMediaImage(
                                pathOrUrl: m.pathOrUrl,
                                memoryBytes: memMap[m.pathOrUrl],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.stageLabelEn.isNotEmpty
                                      ? m.stageLabelEn
                                      : m.pathOrUrl.split('/').last,
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    ChoiceChip(
                                      label: const Text('Cover', style: TextStyle(fontSize: 11)),
                                      selected: isCover,
                                      labelStyle: TextStyle(color: isCover ? Colors.white : AppColors.navy),
                                      onSelected: (_) => setState(() {
                                        _coverPath = m.pathOrUrl;
                                        _dirty = true;
                                      }),
                                    ),
                                    ChoiceChip(
                                      label: Text(l10n.t('before_label'), style: const TextStyle(fontSize: 11)),
                                      selected: _beforeComparePath == m.pathOrUrl,
                                      labelStyle: TextStyle(
                                        color: _beforeComparePath == m.pathOrUrl
                                            ? Colors.white
                                            : AppColors.navy,
                                      ),
                                      onSelected: (sel) => setState(() {
                                        _beforeComparePath = sel ? m.pathOrUrl : null;
                                        _dirty = true;
                                      }),
                                    ),
                                    ChoiceChip(
                                      label: Text(l10n.t('after_label'), style: const TextStyle(fontSize: 11)),
                                      selected: _afterComparePath == m.pathOrUrl,
                                      labelStyle: TextStyle(
                                        color: _afterComparePath == m.pathOrUrl
                                            ? Colors.white
                                            : AppColors.navy,
                                      ),
                                      onSelected: (sel) => setState(() {
                                        _afterComparePath = sel ? m.pathOrUrl : null;
                                        _dirty = true;
                                      }),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_upward, size: 18),
                            onPressed: i > 0
                                ? () => setState(() {
                                      final item = _media.removeAt(i);
                                      _media.insert(i - 1, item);
                                      _dirty = true;
                                    })
                                : null,
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_downward, size: 18),
                            onPressed: i < _media.length - 1
                                ? () => setState(() {
                                      final item = _media.removeAt(i);
                                      _media.insert(i + 1, item);
                                      _dirty = true;
                                    })
                                : null,
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 18),
                            onPressed: () => setState(() {
                              _media.removeAt(i);
                              _dirty = true;
                            }),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                if (hasPair) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.pick('Live Comparison Preview', 'معاينة حية لمقارنة قبل / بعد'),
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ClinicalComparisonSlider(
                    beforePath: _beforeComparePath!,
                    afterPath: _afterComparePath!,
                    beforeBytes: memMap[_beforeComparePath],
                    afterBytes: memMap[_afterComparePath],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppButton(
                    label: l10n.pick('Next: Consent & Publish', 'التالي: الإذن والنشر'),
                    icon: Icons.arrow_forward,
                    onPressed: () => setState(() => _activeTab = 3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConsentPublishTab(
    AppLocalizations l10n,
    bool basicsReady,
    bool consentReady,
    bool isSaving,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.t('consent_section'),
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _checkRow(
              ok: _titleEnCtrl.text.trim().isNotEmpty && _titleArCtrl.text.trim().isNotEmpty,
              label: l10n.pick(
                'Bilingual English & Arabic titles completed',
                'تم إدخال العنوانين بالعربية والإنجليزية',
              ),
            ),
            _checkRow(
              ok: _media.isNotEmpty,
              label: l10n.pick(
                'At least one clinical photograph or radiograph attached',
                'تم إرفاق صورة سريرية أو أشعة واحدة على الأقل',
              ),
            ),
            const Divider(height: 24),
            CheckboxListTile(
              contentPadding: EdgeInsetsDirectional.zero,
              value: _piiCleared,
              title: Text(l10n.t('pii_cleared_label')),
              onChanged: (v) => setState(() {
                _piiCleared = v ?? false;
                _dirty = true;
              }),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsetsDirectional.zero,
              value: _permissionConfirmed,
              title: Text(l10n.t('permission_confirmed_label')),
              onChanged: (v) => setState(() {
                _permissionConfirmed = v ?? false;
                _dirty = true;
              }),
            ),
            if (!consentReady)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 6),
                child: Text(
                  l10n.t('publish_blocked_hint'),
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _pdfPagesCtrl,
              decoration: InputDecoration(labelText: l10n.t('pdf_pages_label')),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _internalNotesCtrl,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.t('internal_notes')),
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                AppButton(
                  label: l10n.t('publish_case'),
                  icon: Icons.publish_outlined,
                  isLoading: isSaving,
                  onPressed: (basicsReady && consentReady) ? _publish : null,
                ),
                if (_status == CaseStatus.published)
                  AppButton(
                    label: l10n.t('unpublish_case'),
                    variant: AppButtonVariant.danger,
                    icon: Icons.unpublished_outlined,
                    onPressed: _unpublish,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _checkRow({required bool ok, required String label}) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle : Icons.radio_button_unchecked,
            color: ok ? AppColors.success : AppColors.textMuted,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: ok ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(AppLocalizations l10n, CaseStatus status) {
    final (bg, fg, label) = switch (status) {
      CaseStatus.published => (AppColors.successSoft, AppColors.success, l10n.t('status_published')),
      CaseStatus.draft => (AppColors.warningSoft, AppColors.warning, l10n.t('status_draft')),
      CaseStatus.archived => (AppColors.surfaceSubtle, AppColors.textMuted, l10n.t('status_archived')),
    };
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Widget _responsiveTwoCol(Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            children: [
              first,
              const SizedBox(height: AppSpacing.md),
              second,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
