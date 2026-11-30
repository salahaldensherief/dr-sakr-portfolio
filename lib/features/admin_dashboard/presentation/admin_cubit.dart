import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/case_category.dart';
import '../../../domain/entities/clinical_case.dart';
import '../../../domain/entities/doctor_profile.dart';
import '../../../domain/entities/site_settings.dart';
import '../../../domain/repositories/portfolio_repository.dart';
import '../../public_portfolio/presentation/public_portfolio_state.dart';
import 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  final PortfolioRepository _repository;

  AdminCubit(this._repository) : super(const AdminState());

  bool get isCloudConnected => _repository.isCloudConnected;

  Future<void> loadWorkspace() async {
    emit(state.copyWith(status: RequestStatus.loading, clearError: true));
    try {
      final ws = await _repository.loadAdminWorkspace();
      emit(state.copyWith(status: RequestStatus.success, workspace: ws, clearError: true));
    } catch (e) {
      emit(state.copyWith(status: RequestStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<bool> _runMutation(Future<void> Function() action, {String? successMessage}) async {
    emit(state.copyWith(saveStatus: RequestStatus.loading, clearError: true, clearToast: true));
    try {
      await action();
      final ws = await _repository.loadAdminWorkspace();
      emit(state.copyWith(
        status: RequestStatus.success,
        saveStatus: RequestStatus.success,
        workspace: ws,
        toastMessage: successMessage,
        clearError: true,
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(
        saveStatus: RequestStatus.failure,
        errorMessage: e.toString().replaceFirst('Bad state: ', '').replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearToast: true));
  }

  Future<bool> saveProfile(DoctorProfile profile, String msg) =>
      _runMutation(() => _repository.saveDoctorProfile(profile), successMessage: msg);

  Future<bool> saveSettings(SiteSettings settings, String msg) =>
      _runMutation(() => _repository.saveSiteSettings(settings), successMessage: msg);

  Future<bool> saveSections(List<SiteSection> sections, String msg) =>
      _runMutation(() => _repository.saveSiteSections(sections), successMessage: msg);

  Future<bool> saveCategory(CaseCategory cat, String msg) =>
      _runMutation(() => _repository.saveCategory(cat), successMessage: msg);

  Future<bool> deleteCategory(String id, String msg) =>
      _runMutation(() => _repository.deleteOrArchiveCategory(id), successMessage: msg);

  Future<bool> saveService(ClinicalService srv, String msg) =>
      _runMutation(() => _repository.saveService(srv), successMessage: msg);

  Future<bool> deleteService(String id, String msg) =>
      _runMutation(() => _repository.deleteService(id), successMessage: msg);

  Future<bool> saveFaq(FaqItem faq, String msg) =>
      _runMutation(() => _repository.saveFaq(faq), successMessage: msg);

  Future<bool> deleteFaq(String id, String msg) =>
      _runMutation(() => _repository.deleteFaq(id), successMessage: msg);

  Future<ClinicalCase?> saveCaseDraft(ClinicalCase draft, String msg) async {
    ClinicalCase? saved;
    final ok = await _runMutation(() async {
      saved = await _repository.saveCaseDraft(draft);
    }, successMessage: msg);
    return ok ? saved : null;
  }

  Future<ClinicalCase?> duplicateCase(String caseId, String msg) async {
    ClinicalCase? copy;
    final ok = await _runMutation(() async {
      copy = await _repository.duplicateCaseAsDraft(caseId);
    }, successMessage: msg);
    return ok ? copy : null;
  }

  Future<bool> publishCase(String caseId, String msg) =>
      _runMutation(() => _repository.publishCase(caseId), successMessage: msg);

  Future<bool> unpublishCase(String caseId, String msg, {CaseStatus target = CaseStatus.archived}) =>
      _runMutation(
        () => _repository.unpublishCase(caseId, targetStatus: target),
        successMessage: msg,
      );

  Future<MediaAssetItem?> uploadMedia({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    required String altEn,
    required String altAr,
    required String successMsg,
  }) async {
    MediaAssetItem? created;
    final ok = await _runMutation(() async {
      created = await _repository.uploadMedia(
        fileName: fileName,
        bytes: bytes,
        mimeType: mimeType,
        altEn: altEn,
        altAr: altAr,
      );
    }, successMessage: successMsg);
    return ok ? created : null;
  }

  Future<bool> deleteMedia(String mediaId, String msg) =>
      _runMutation(() => _repository.deleteMediaAsset(mediaId), successMessage: msg);

  Future<bool> updateInquiry(String id, InquiryStatus status, String note, String msg) =>
      _runMutation(() => _repository.updateInquiryStatus(id, status, note), successMessage: msg);
}
