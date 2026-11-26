import '../data/image_assets.dart';

enum CaseCategory { all, anterior, posterior, endo, veneers }

class DentalCaseModel {
  final String id;
  final String title;
  final String description;
  final CaseImagePair images;
  final CaseCategory category;
  final List<String> clinicalSteps;
  final String materialsUsed;

  const DentalCaseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.images,
    required this.category,
    required this.clinicalSteps,
    required this.materialsUsed,
  });
}
