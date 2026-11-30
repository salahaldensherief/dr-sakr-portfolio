import 'package:equatable/equatable.dart';
import '../../../domain/entities/admin_session.dart';
import '../../public_portfolio/presentation/public_portfolio_state.dart';

class AuthState extends Equatable {
  final RequestStatus status;
  final AdminSession? session;
  final String? errorMessage;

  const AuthState({
    this.status = RequestStatus.initial,
    this.session,
    this.errorMessage,
  });

  bool get isAuthenticated => session != null;

  AuthState copyWith({
    RequestStatus? status,
    AdminSession? session,
    bool clearSession = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, session, errorMessage];
}
