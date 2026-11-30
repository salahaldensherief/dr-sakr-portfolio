import 'package:equatable/equatable.dart';

class CaseCategory extends Equatable {
  final String id;
  final String slug;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;
  final int sortOrder;
  final bool isPublished;
  final bool isArchived;

  const CaseCategory({
    required this.id,
    required this.slug,
    required this.nameEn,
    required this.nameAr,
    this.descriptionEn = '',
    this.descriptionAr = '',
    this.sortOrder = 0,
    this.isPublished = true,
    this.isArchived = false,
  });

  CaseCategory copyWith({
    String? id,
    String? slug,
    String? nameEn,
    String? nameAr,
    String? descriptionEn,
    String? descriptionAr,
    int? sortOrder,
    bool? isPublished,
    bool? isArchived,
  }) {
    return CaseCategory(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      nameEn: nameEn ?? this.nameEn,
      nameAr: nameAr ?? this.nameAr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      sortOrder: sortOrder ?? this.sortOrder,
      isPublished: isPublished ?? this.isPublished,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  @override
  List<Object?> get props => [
        id,
        slug,
        nameEn,
        nameAr,
        descriptionEn,
        descriptionAr,
        sortOrder,
        isPublished,
        isArchived,
      ];
}

class ClinicalService extends Equatable {
  final String id;
  final String? categoryId;
  final String titleEn;
  final String titleAr;
  final String descriptionEn;
  final String descriptionAr;
  final String iconKey;
  final int sortOrder;
  final bool isPublished;
  final bool isArchived;

  const ClinicalService({
    required this.id,
    this.categoryId,
    required this.titleEn,
    required this.titleAr,
    required this.descriptionEn,
    required this.descriptionAr,
    this.iconKey = 'medical_services',
    this.sortOrder = 0,
    this.isPublished = true,
    this.isArchived = false,
  });

  ClinicalService copyWith({
    String? id,
    String? categoryId,
    String? titleEn,
    String? titleAr,
    String? descriptionEn,
    String? descriptionAr,
    String? iconKey,
    int? sortOrder,
    bool? isPublished,
    bool? isArchived,
  }) {
    return ClinicalService(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      titleEn: titleEn ?? this.titleEn,
      titleAr: titleAr ?? this.titleAr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      iconKey: iconKey ?? this.iconKey,
      sortOrder: sortOrder ?? this.sortOrder,
      isPublished: isPublished ?? this.isPublished,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  @override
  List<Object?> get props => [
        id,
        categoryId,
        titleEn,
        titleAr,
        descriptionEn,
        descriptionAr,
        iconKey,
        sortOrder,
        isPublished,
        isArchived,
      ];
}
