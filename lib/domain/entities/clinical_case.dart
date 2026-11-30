import 'package:equatable/equatable.dart';

enum CaseStatus { draft, published, archived }

enum ClinicalMediaType {
  clinicalPhoto,
  radiograph,
  cbct,
  negativeRadiograph,
  extractedTooth,
}

class CaseStage extends Equatable {
  final String id;
  final int order;
  final String titleEn;
  final String titleAr;
  final String notesEn;
  final String notesAr;

  const CaseStage({
    required this.id,
    required this.order,
    required this.titleEn,
    required this.titleAr,
    this.notesEn = '',
    this.notesAr = '',
  });

  CaseStage copyWith({
    String? id,
    int? order,
    String? titleEn,
    String? titleAr,
    String? notesEn,
    String? notesAr,
  }) {
    return CaseStage(
      id: id ?? this.id,
      order: order ?? this.order,
      titleEn: titleEn ?? this.titleEn,
      titleAr: titleAr ?? this.titleAr,
      notesEn: notesEn ?? this.notesEn,
      notesAr: notesAr ?? this.notesAr,
    );
  }

  @override
  List<Object?> get props => [id, order, titleEn, titleAr, notesEn, notesAr];
}

class CaseMediaItem extends Equatable {
  final String id;
  final String mediaAssetId;
  final String pathOrUrl;
  final ClinicalMediaType mediaType;
  final String stageLabelEn;
  final String stageLabelAr;
  final String captionEn;
  final String captionAr;
  final int sortOrder;

  const CaseMediaItem({
    required this.id,
    required this.mediaAssetId,
    required this.pathOrUrl,
    required this.mediaType,
    this.stageLabelEn = '',
    this.stageLabelAr = '',
    this.captionEn = '',
    this.captionAr = '',
    this.sortOrder = 0,
  });

  CaseMediaItem copyWith({
    String? id,
    String? mediaAssetId,
    String? pathOrUrl,
    ClinicalMediaType? mediaType,
    String? stageLabelEn,
    String? stageLabelAr,
    String? captionEn,
    String? captionAr,
    int? sortOrder,
  }) {
    return CaseMediaItem(
      id: id ?? this.id,
      mediaAssetId: mediaAssetId ?? this.mediaAssetId,
      pathOrUrl: pathOrUrl ?? this.pathOrUrl,
      mediaType: mediaType ?? this.mediaType,
      stageLabelEn: stageLabelEn ?? this.stageLabelEn,
      stageLabelAr: stageLabelAr ?? this.stageLabelAr,
      captionEn: captionEn ?? this.captionEn,
      captionAr: captionAr ?? this.captionAr,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  List<Object?> get props => [
        id,
        mediaAssetId,
        pathOrUrl,
        mediaType,
        stageLabelEn,
        stageLabelAr,
        captionEn,
        captionAr,
        sortOrder,
      ];
}

class ClinicalCase extends Equatable {
  final String id;
  final String slug;
  final String categoryId;
  final CaseStatus status;
  final String titleEn;
  final String titleAr;
  final String patientSummaryEn;
  final String patientSummaryAr;
  final String clinicalDescriptionEn;
  final String clinicalDescriptionAr;
  final String presentingComplaintEn;
  final String presentingComplaintAr;
  final String materialsEn;
  final String materialsAr;
  final String followUpEn;
  final String followUpAr;
  final List<String> tags;
  final String coverImagePath;
  final String? beforeComparePath;
  final String? afterComparePath;
  final List<CaseStage> stages;
  final List<CaseMediaItem> media;
  final bool isFeatured;
  final int displayOrder;
  final List<int> sourcePdfPages;
  final String internalNotes;
  final bool piiCleared;
  final bool permissionConfirmed;
  final int publishedRevision;
  final bool hasUnpublishedEdits;
  final DateTime updatedAt;

  const ClinicalCase({
    required this.id,
    required this.slug,
    required this.categoryId,
    required this.status,
    required this.titleEn,
    required this.titleAr,
    required this.patientSummaryEn,
    required this.patientSummaryAr,
    required this.clinicalDescriptionEn,
    required this.clinicalDescriptionAr,
    this.presentingComplaintEn = '',
    this.presentingComplaintAr = '',
    this.materialsEn = '',
    this.materialsAr = '',
    this.followUpEn = '',
    this.followUpAr = '',
    this.tags = const [],
    required this.coverImagePath,
    this.beforeComparePath,
    this.afterComparePath,
    this.stages = const [],
    this.media = const [],
    this.isFeatured = false,
    this.displayOrder = 0,
    this.sourcePdfPages = const [],
    this.internalNotes = '',
    this.piiCleared = false,
    this.permissionConfirmed = false,
    this.publishedRevision = 0,
    this.hasUnpublishedEdits = false,
    required this.updatedAt,
  });

  bool get hasComparableBeforeAfter =>
      beforeComparePath != null &&
      beforeComparePath!.isNotEmpty &&
      afterComparePath != null &&
      afterComparePath!.isNotEmpty;

  bool get isReadyToPublish =>
      titleEn.trim().isNotEmpty &&
      titleAr.trim().isNotEmpty &&
      piiCleared &&
      permissionConfirmed;

  ClinicalCase copyWith({
    String? id,
    String? slug,
    String? categoryId,
    CaseStatus? status,
    String? titleEn,
    String? titleAr,
    String? patientSummaryEn,
    String? patientSummaryAr,
    String? clinicalDescriptionEn,
    String? clinicalDescriptionAr,
    String? presentingComplaintEn,
    String? presentingComplaintAr,
    String? materialsEn,
    String? materialsAr,
    String? followUpEn,
    String? followUpAr,
    List<String>? tags,
    String? coverImagePath,
    String? beforeComparePath,
    bool clearBeforeCompare = false,
    String? afterComparePath,
    bool clearAfterCompare = false,
    List<CaseStage>? stages,
    List<CaseMediaItem>? media,
    bool? isFeatured,
    int? displayOrder,
    List<int>? sourcePdfPages,
    String? internalNotes,
    bool? piiCleared,
    bool? permissionConfirmed,
    int? publishedRevision,
    bool? hasUnpublishedEdits,
    DateTime? updatedAt,
  }) {
    return ClinicalCase(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      categoryId: categoryId ?? this.categoryId,
      status: status ?? this.status,
      titleEn: titleEn ?? this.titleEn,
      titleAr: titleAr ?? this.titleAr,
      patientSummaryEn: patientSummaryEn ?? this.patientSummaryEn,
      patientSummaryAr: patientSummaryAr ?? this.patientSummaryAr,
      clinicalDescriptionEn: clinicalDescriptionEn ?? this.clinicalDescriptionEn,
      clinicalDescriptionAr: clinicalDescriptionAr ?? this.clinicalDescriptionAr,
      presentingComplaintEn: presentingComplaintEn ?? this.presentingComplaintEn,
      presentingComplaintAr: presentingComplaintAr ?? this.presentingComplaintAr,
      materialsEn: materialsEn ?? this.materialsEn,
      materialsAr: materialsAr ?? this.materialsAr,
      followUpEn: followUpEn ?? this.followUpEn,
      followUpAr: followUpAr ?? this.followUpAr,
      tags: tags ?? this.tags,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      beforeComparePath: clearBeforeCompare ? null : (beforeComparePath ?? this.beforeComparePath),
      afterComparePath: clearAfterCompare ? null : (afterComparePath ?? this.afterComparePath),
      stages: stages ?? this.stages,
      media: media ?? this.media,
      isFeatured: isFeatured ?? this.isFeatured,
      displayOrder: displayOrder ?? this.displayOrder,
      sourcePdfPages: sourcePdfPages ?? this.sourcePdfPages,
      internalNotes: internalNotes ?? this.internalNotes,
      piiCleared: piiCleared ?? this.piiCleared,
      permissionConfirmed: permissionConfirmed ?? this.permissionConfirmed,
      publishedRevision: publishedRevision ?? this.publishedRevision,
      hasUnpublishedEdits: hasUnpublishedEdits ?? this.hasUnpublishedEdits,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        slug,
        categoryId,
        status,
        titleEn,
        titleAr,
        patientSummaryEn,
        patientSummaryAr,
        clinicalDescriptionEn,
        clinicalDescriptionAr,
        presentingComplaintEn,
        presentingComplaintAr,
        materialsEn,
        materialsAr,
        followUpEn,
        followUpAr,
        tags,
        coverImagePath,
        beforeComparePath,
        afterComparePath,
        stages,
        media,
        isFeatured,
        displayOrder,
        sourcePdfPages,
        internalNotes,
        piiCleared,
        permissionConfirmed,
        publishedRevision,
        hasUnpublishedEdits,
        updatedAt,
      ];
}
