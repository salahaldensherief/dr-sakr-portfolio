import 'dart:typed_data';
import 'package:equatable/equatable.dart';

class SiteSettings extends Equatable {
  final String defaultLocale;
  final String phone;
  final String whatsapp;
  final String email;
  final String instagramUrl;
  final String linkedinUrl;
  final String clinicLocationEn;
  final String clinicLocationAr;
  final String clinicHoursEn;
  final String clinicHoursAr;
  final String seoTitleEn;
  final String seoTitleAr;
  final String seoDescriptionEn;
  final String seoDescriptionAr;
  final bool enableInquiries;
  final bool enablePdfDownload;

  const SiteSettings({
    this.defaultLocale = 'en',
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.instagramUrl,
    this.linkedinUrl = '',
    this.clinicLocationEn = '',
    this.clinicLocationAr = '',
    this.clinicHoursEn = '',
    this.clinicHoursAr = '',
    required this.seoTitleEn,
    required this.seoTitleAr,
    required this.seoDescriptionEn,
    required this.seoDescriptionAr,
    this.enableInquiries = true,
    this.enablePdfDownload = false,
  });

  SiteSettings copyWith({
    String? defaultLocale,
    String? phone,
    String? whatsapp,
    String? email,
    String? instagramUrl,
    String? linkedinUrl,
    String? clinicLocationEn,
    String? clinicLocationAr,
    String? clinicHoursEn,
    String? clinicHoursAr,
    String? seoTitleEn,
    String? seoTitleAr,
    String? seoDescriptionEn,
    String? seoDescriptionAr,
    bool? enableInquiries,
    bool? enablePdfDownload,
  }) {
    return SiteSettings(
      defaultLocale: defaultLocale ?? this.defaultLocale,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      email: email ?? this.email,
      instagramUrl: instagramUrl ?? this.instagramUrl,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      clinicLocationEn: clinicLocationEn ?? this.clinicLocationEn,
      clinicLocationAr: clinicLocationAr ?? this.clinicLocationAr,
      clinicHoursEn: clinicHoursEn ?? this.clinicHoursEn,
      clinicHoursAr: clinicHoursAr ?? this.clinicHoursAr,
      seoTitleEn: seoTitleEn ?? this.seoTitleEn,
      seoTitleAr: seoTitleAr ?? this.seoTitleAr,
      seoDescriptionEn: seoDescriptionEn ?? this.seoDescriptionEn,
      seoDescriptionAr: seoDescriptionAr ?? this.seoDescriptionAr,
      enableInquiries: enableInquiries ?? this.enableInquiries,
      enablePdfDownload: enablePdfDownload ?? this.enablePdfDownload,
    );
  }

  @override
  List<Object?> get props => [
        defaultLocale,
        phone,
        whatsapp,
        email,
        instagramUrl,
        linkedinUrl,
        clinicLocationEn,
        clinicLocationAr,
        clinicHoursEn,
        clinicHoursAr,
        seoTitleEn,
        seoTitleAr,
        seoDescriptionEn,
        seoDescriptionAr,
        enableInquiries,
        enablePdfDownload,
      ];
}

class SiteSection extends Equatable {
  final String key;
  final String titleEn;
  final String titleAr;
  final String subtitleEn;
  final String subtitleAr;
  final int sortOrder;
  final bool isVisible;

  const SiteSection({
    required this.key,
    required this.titleEn,
    required this.titleAr,
    this.subtitleEn = '',
    this.subtitleAr = '',
    required this.sortOrder,
    this.isVisible = true,
  });

  SiteSection copyWith({
    String? key,
    String? titleEn,
    String? titleAr,
    String? subtitleEn,
    String? subtitleAr,
    int? sortOrder,
    bool? isVisible,
  }) {
    return SiteSection(
      key: key ?? this.key,
      titleEn: titleEn ?? this.titleEn,
      titleAr: titleAr ?? this.titleAr,
      subtitleEn: subtitleEn ?? this.subtitleEn,
      subtitleAr: subtitleAr ?? this.subtitleAr,
      sortOrder: sortOrder ?? this.sortOrder,
      isVisible: isVisible ?? this.isVisible,
    );
  }

  @override
  List<Object?> get props => [key, titleEn, titleAr, subtitleEn, subtitleAr, sortOrder, isVisible];
}

class FaqItem extends Equatable {
  final String id;
  final String questionEn;
  final String questionAr;
  final String answerEn;
  final String answerAr;
  final int sortOrder;
  final bool isPublished;

  const FaqItem({
    required this.id,
    required this.questionEn,
    required this.questionAr,
    required this.answerEn,
    required this.answerAr,
    this.sortOrder = 0,
    this.isPublished = true,
  });

  FaqItem copyWith({
    String? id,
    String? questionEn,
    String? questionAr,
    String? answerEn,
    String? answerAr,
    int? sortOrder,
    bool? isPublished,
  }) {
    return FaqItem(
      id: id ?? this.id,
      questionEn: questionEn ?? this.questionEn,
      questionAr: questionAr ?? this.questionAr,
      answerEn: answerEn ?? this.answerEn,
      answerAr: answerAr ?? this.answerAr,
      sortOrder: sortOrder ?? this.sortOrder,
      isPublished: isPublished ?? this.isPublished,
    );
  }

  @override
  List<Object?> get props => [id, questionEn, questionAr, answerEn, answerAr, sortOrder, isPublished];
}

enum InquiryStatus { newInquiry, contacted, closed }

class InquiryItem extends Equatable {
  final String id;
  final String senderName;
  final String contactChannel;
  final String contactValue;
  final String message;
  final String? relatedCaseSlug;
  final InquiryStatus status;
  final String internalNote;
  final DateTime createdAt;

  const InquiryItem({
    required this.id,
    required this.senderName,
    required this.contactChannel,
    required this.contactValue,
    required this.message,
    this.relatedCaseSlug,
    this.status = InquiryStatus.newInquiry,
    this.internalNote = '',
    required this.createdAt,
  });

  InquiryItem copyWith({
    InquiryStatus? status,
    String? internalNote,
  }) {
    return InquiryItem(
      id: id,
      senderName: senderName,
      contactChannel: contactChannel,
      contactValue: contactValue,
      message: message,
      relatedCaseSlug: relatedCaseSlug,
      status: status ?? this.status,
      internalNote: internalNote ?? this.internalNote,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        senderName,
        contactChannel,
        contactValue,
        message,
        relatedCaseSlug,
        status,
        internalNote,
        createdAt,
      ];
}

class MediaAssetItem extends Equatable {
  final String id;
  final String fileName;
  final String pathOrUrl;
  final Uint8List? memoryBytes;
  final String mimeType;
  final int byteSize;
  final String altEn;
  final String altAr;
  final bool piiCleared;
  final bool permissionConfirmed;
  final bool isPublic;
  final DateTime uploadedAt;

  const MediaAssetItem({
    required this.id,
    required this.fileName,
    required this.pathOrUrl,
    this.memoryBytes,
    this.mimeType = 'image/jpeg',
    this.byteSize = 0,
    this.altEn = '',
    this.altAr = '',
    this.piiCleared = true,
    this.permissionConfirmed = true,
    this.isPublic = true,
    required this.uploadedAt,
  });

  MediaAssetItem copyWith({
    String? altEn,
    String? altAr,
    bool? piiCleared,
    bool? permissionConfirmed,
    bool? isPublic,
  }) {
    return MediaAssetItem(
      id: id,
      fileName: fileName,
      pathOrUrl: pathOrUrl,
      memoryBytes: memoryBytes,
      mimeType: mimeType,
      byteSize: byteSize,
      altEn: altEn ?? this.altEn,
      altAr: altAr ?? this.altAr,
      piiCleared: piiCleared ?? this.piiCleared,
      permissionConfirmed: permissionConfirmed ?? this.permissionConfirmed,
      isPublic: isPublic ?? this.isPublic,
      uploadedAt: uploadedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        fileName,
        pathOrUrl,
        mimeType,
        byteSize,
        altEn,
        altAr,
        piiCleared,
        permissionConfirmed,
        isPublic,
        uploadedAt,
      ];
}

class ActivityLogEntry extends Equatable {
  final String id;
  final String actorName;
  final String entityType;
  final String entityId;
  final String action;
  final String summary;
  final DateTime createdAt;

  const ActivityLogEntry({
    required this.id,
    required this.actorName,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.summary,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, actorName, entityType, entityId, action, summary, createdAt];
}
