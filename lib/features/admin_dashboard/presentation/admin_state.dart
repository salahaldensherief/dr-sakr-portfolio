import 'package:equatable/equatable.dart';
import '../../../domain/repositories/portfolio_repository.dart';
import '../../public_portfolio/presentation/public_portfolio_state.dart';

class AdminState extends Equatable {
  final RequestStatus status;
  final RequestStatus saveStatus;
  final AdminWorkspaceBundle? workspace;
  final String? errorMessage;
  final String? toastMessage;

  const AdminState({
    this.status = RequestStatus.initial,
    this.saveStatus = RequestStatus.initial,
    this.workspace,
    this.errorMessage,
    this.toastMessage,
  });

  AdminState copyWith({
    RequestStatus? status,
    RequestStatus? saveStatus,
    AdminWorkspaceBundle? workspace,
    String? errorMessage,
    bool clearError = false,
    String? toastMessage,
    bool clearToast = false,
  }) {
    return AdminState(
      status: status ?? this.status,
      saveStatus: saveStatus ?? this.saveStatus,
      workspace: workspace ?? this.workspace,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      toastMessage: clearToast ? null : (toastMessage ?? this.toastMessage),
    );
  }

  @override
  List<Object?> get props => [status, saveStatus, workspace, errorMessage, toastMessage];
}
