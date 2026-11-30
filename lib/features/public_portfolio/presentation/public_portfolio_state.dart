import 'package:equatable/equatable.dart';
import '../../../domain/entities/clinical_case.dart';
import '../../../domain/repositories/portfolio_repository.dart';

enum RequestStatus { initial, loading, success, failure }

class PublicPortfolioState extends Equatable {
  final RequestStatus status;
  final PublicPortfolioBundle? bundle;
  final String? errorMessage;
  final String selectedCategoryId;
  final String searchQuery;
  final RequestStatus inquiryStatus;
  final String? inquiryError;

  const PublicPortfolioState({
    this.status = RequestStatus.initial,
    this.bundle,
    this.errorMessage,
    this.selectedCategoryId = 'all',
    this.searchQuery = '',
    this.inquiryStatus = RequestStatus.initial,
    this.inquiryError,
  });

  List<ClinicalCase> get filteredCases {
    final cases = bundle?.publishedCases ?? const [];
    final q = searchQuery.trim().toLowerCase();
    return cases.where((c) {
      final matchesCat = selectedCategoryId == 'all' || c.categoryId == selectedCategoryId;
      if (!matchesCat) return false;
      if (q.isEmpty) return true;
      return c.titleEn.toLowerCase().contains(q) ||
          c.titleAr.toLowerCase().contains(q) ||
          c.patientSummaryEn.toLowerCase().contains(q) ||
          c.patientSummaryAr.toLowerCase().contains(q) ||
          c.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  List<ClinicalCase> get featuredCases {
    final cases = bundle?.publishedCases ?? const [];
    final featured = cases.where((c) => c.isFeatured).toList();
    return featured.isNotEmpty ? featured : cases.take(6).toList();
  }

  PublicPortfolioState copyWith({
    RequestStatus? status,
    PublicPortfolioBundle? bundle,
    String? errorMessage,
    bool clearError = false,
    String? selectedCategoryId,
    String? searchQuery,
    RequestStatus? inquiryStatus,
    String? inquiryError,
    bool clearInquiryError = false,
  }) {
    return PublicPortfolioState(
      status: status ?? this.status,
      bundle: bundle ?? this.bundle,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      searchQuery: searchQuery ?? this.searchQuery,
      inquiryStatus: inquiryStatus ?? this.inquiryStatus,
      inquiryError: clearInquiryError ? null : (inquiryError ?? this.inquiryError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        bundle,
        errorMessage,
        selectedCategoryId,
        searchQuery,
        inquiryStatus,
        inquiryError,
      ];
}
