import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/admin_session.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../public_portfolio/presentation/public_portfolio_state.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final ValueNotifier<int> routerRefreshNotifier = ValueNotifier<int>(0);
  StreamSubscription<AdminSession?>? _sub;

  AuthCubit(this._authRepository)
      : super(AuthState(session: _authRepository.currentSession)) {
    _sub = _authRepository.sessionChanges.listen((session) {
      emit(state.copyWith(
        status: RequestStatus.success,
        session: session,
        clearSession: session == null,
        clearError: true,
      ));
      routerRefreshNotifier.value++;
    });
  }

  bool get isCloudAuth => _authRepository.isCloudAuth;

  Future<bool> signIn({required String email, required String password}) async {
    emit(state.copyWith(status: RequestStatus.loading, clearError: true));
    try {
      final session = await _authRepository.signIn(email: email, password: password);
      emit(state.copyWith(status: RequestStatus.success, session: session, clearError: true));
      routerRefreshNotifier.value++;
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: RequestStatus.failure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    emit(const AuthState(status: RequestStatus.initial));
    routerRefreshNotifier.value++;
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    routerRefreshNotifier.dispose();
    return super.close();
  }
}
