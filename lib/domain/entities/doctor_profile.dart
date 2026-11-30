import 'package:equatable/equatable.dart';

enum CredentialType { education, experience, skill, certification }

class DoctorCredential extends Equatable {
  final String id;
  final CredentialType type;
  final String titleEn;
  final String titleAr;
  final String subtitleEn;
  final String subtitleAr;
  final String periodEn;
  final String periodAr;
  final int sortOrder;
  final bool isPublished;

  const DoctorCredential({
    required this.id,
    required this.type,
    required this.titleEn,
    required this.titleAr,
    this.subtitleEn = '',
    this.subtitleAr = '',
    this.periodEn = '',
    this.periodAr = '',
    this.sortOrder = 0,
    this.isPublished = true,
  });

  DoctorCredential copyWith({
    String? id,
    CredentialType? type,
    String? titleEn,
    String? titleAr,
    String? subtitleEn,
    String? subtitleAr,
    String? periodEn,
    String? periodAr,
    int? sortOrder,
    bool? isPublished,
  }) {
    return DoctorCredential(
      id: id ?? this.id,
      type: type ?? this.type,
      titleEn: titleEn ?? this.titleEn,
      titleAr: titleAr ?? this.titleAr,
      subtitleEn: subtitleEn ?? this.subtitleEn,
      subtitleAr: subtitleAr ?? this.subtitleAr,
      periodEn: periodEn ?? this.periodEn,
      periodAr: periodAr ?? this.periodAr,
      sortOrder: sortOrder ?? this.sortOrder,
      isPublished: isPublished ?? this.isPublished,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        titleEn,
        titleAr,
        subtitleEn,
        subtitleAr,
        periodEn,
        periodAr,
        sortOrder,
        isPublished,
      ];
}

class DoctorProfile extends Equatable {
  final String fullNameEn;
  final String fullNameAr;
  final String brandShortEn;
  final String brandShortAr;
  final String headlineEn;
  final String headlineAr;
  final String degreeEn;
  final String degreeAr;
  final int graduationYear;
  final String bioEn;
  final String bioAr;
  final String portraitPath;
  final String graduationPhotoPath;
  final String clinicalActionPhotoPath;
  final List<DoctorCredential> credentials;

  const DoctorProfile({
    required this.fullNameEn,
    required this.fullNameAr,
    required this.brandShortEn,
    required this.brandShortAr,
    required this.headlineEn,
    required this.headlineAr,
    required this.degreeEn,
    required this.degreeAr,
    required this.graduationYear,
    required this.bioEn,
    required this.bioAr,
    required this.portraitPath,
    required this.graduationPhotoPath,
    required this.clinicalActionPhotoPath,
    required this.credentials,
  });

  DoctorProfile copyWith({
    String? fullNameEn,
    String? fullNameAr,
    String? brandShortEn,
    String? brandShortAr,
    String? headlineEn,
    String? headlineAr,
    String? degreeEn,
    String? degreeAr,
    int? graduationYear,
    String? bioEn,
    String? bioAr,
    String? portraitPath,
    String? graduationPhotoPath,
    String? clinicalActionPhotoPath,
    List<DoctorCredential>? credentials,
  }) {
    return DoctorProfile(
      fullNameEn: fullNameEn ?? this.fullNameEn,
      fullNameAr: fullNameAr ?? this.fullNameAr,
      brandShortEn: brandShortEn ?? this.brandShortEn,
      brandShortAr: brandShortAr ?? this.brandShortAr,
      headlineEn: headlineEn ?? this.headlineEn,
      headlineAr: headlineAr ?? this.headlineAr,
      degreeEn: degreeEn ?? this.degreeEn,
      degreeAr: degreeAr ?? this.degreeAr,
      graduationYear: graduationYear ?? this.graduationYear,
      bioEn: bioEn ?? this.bioEn,
      bioAr: bioAr ?? this.bioAr,
      portraitPath: portraitPath ?? this.portraitPath,
      graduationPhotoPath: graduationPhotoPath ?? this.graduationPhotoPath,
      clinicalActionPhotoPath: clinicalActionPhotoPath ?? this.clinicalActionPhotoPath,
      credentials: credentials ?? this.credentials,
    );
  }

  @override
  List<Object?> get props => [
        fullNameEn,
        fullNameAr,
        brandShortEn,
        brandShortAr,
        headlineEn,
        headlineAr,
        degreeEn,
        degreeAr,
        graduationYear,
        bioEn,
        bioAr,
        portraitPath,
        graduationPhotoPath,
        clinicalActionPhotoPath,
        credentials,
      ];
}
