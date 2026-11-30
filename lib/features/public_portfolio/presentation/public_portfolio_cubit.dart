import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/portfolio_repository.dart';
import 'public_portfolio_state.dart';

class PublicPortfolioCubit extends Cubit<PublicPortfolioState> {
  final PortfolioRepository _repository;
  StreamSubscription<void>? _changeSub;

  PublicPortfolioCubit(this._repository) : super(const PublicPortfolioState()) {
    _changeSub = _repository.onPublicContentChanged.listen((_) {
      load();
    });
  }

  Future<void> load() async {
    if (state.bundle == null) {
      emit(state.copyWith(status: RequestStatus.loading, clearError: true));
    }
    try {
      final bundle = await _repository.loadPublicPortfolio();
      emit(state.copyWith(status: RequestStatus.success, bundle: bundle, clearError: true));
    } catch (e) {
      emit(state.copyWith(
        status: RequestStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  void selectCategory(String categoryId) {
    emit(state.copyWith(selectedCategoryId: categoryId));
  }

  void updateSearch(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void clearFilters() {
    emit(state.copyWith(selectedCategoryId: 'all', searchQuery: ''));
  }

  Future<bool> submitInquiry({
    required String senderName,
    required String contactChannel,
    required String contactValue,
    required String message,
    String? relatedCaseSlug,
  }) async {
    emit(state.copyWith(inquiryStatus: RequestStatus.loading, clearInquiryError: true));
    try {
      await _repository.submitInquiry(
        senderName: senderName,
        contactChannel: contactChannel,
        contactValue: contactValue,
        message: message,
        relatedCaseSlug: relatedCaseSlug,
      );
      emit(state.copyWith(inquiryStatus: RequestStatus.success, clearInquiryError: true));
      return true;
    } catch (e) {
      emit(state.copyWith(
        inquiryStatus: RequestStatus.failure,
        inquiryError: e.toString(),
      ));
      return false;
    }
  }

  void resetInquiryFeedback() {
    emit(state.copyWith(inquiryStatus: RequestStatus.initial, clearInquiryError: true));
  }

  @override
  Future<void> close() async {
    await _changeSub?.cancel();
    return super.close();
  }
}
