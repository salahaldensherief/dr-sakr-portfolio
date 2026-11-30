import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/admin_session.dart';
import '../../domain/repositories/auth_repository.dart';

/// Local preview auth repository used ONLY when Supabase env vars are not configured.
/// Clearly flagged via `isLocalPreview = true` so it is never confused with cloud auth.
class LocalPreviewAuthRepository implements AuthRepository {
  static const String previewEmail = 'admin@drsakr.local';
  static const String previewPassword = 'preview-admin-2025';

  final StreamController<AdminSession?> _controller = StreamController<AdminSession?>.broadcast();
  AdminSession? _session;

  @override
  bool get isCloudAuth => false;

  @override
  AdminSession? get currentSession => _session;

  @override
  Stream<AdminSession?> get sessionChanges => _controller.stream;

  @override
  Future<AdminSession?> restoreSession() async => _session;

  @override
  Future<AdminSession> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().toLowerCase() != previewEmail || password != previewPassword) {
      throw Exception('Invalid preview credentials.');
    }
    const session = AdminSession(
      userId: 'local-preview-admin',
      email: previewEmail,
      displayName: 'Dr. Muhammad Magdy Sakr',
      role: AdminRole.admin,
      isLocalPreview: true,
    );
    _session = session;
    _controller.add(session);
    return session;
  }

  @override
  Future<void> signOut() async {
    _session = null;
    _controller.add(null);
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}

/// Production Supabase Auth repository that validates active membership in `public.admin_users`.
/// Never relies on client-editable user_metadata for admin authorization.
class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client;
  final StreamController<AdminSession?> _controller = StreamController<AdminSession?>.broadcast();
  StreamSubscription<AuthState>? _authSub;
  AdminSession? _session;

  SupabaseAuthRepository(this._client) {
    _authSub = _client.auth.onAuthStateChange.listen((authState) async {
      final event = authState.event;
      if (event == AuthChangeEvent.signedOut) {
        _setSession(null);
      } else if (event == AuthChangeEvent.tokenRefreshed ||
          event == AuthChangeEvent.userUpdated) {
        final user = authState.session?.user;
        if (user == null) {
          _setSession(null);
        } else {
          await _verifyAndSetAdminSession(user);
        }
      }
    });
  }

  @override
  bool get isCloudAuth => true;

  @override
  AdminSession? get currentSession => _session;

  @override
  Stream<AdminSession?> get sessionChanges => _controller.stream;

  void _setSession(AdminSession? next) {
    if (_session == next) return;
    _session = next;
    if (!_controller.isClosed) {
      _controller.add(next);
    }
  }

  Future<AdminSession?> _verifyAndSetAdminSession(
    User user, {
    String? fallbackEmail,
    bool throwOnDenied = false,
  }) async {
    try {
      // Always verify active membership in public.admin_users (enforced by RLS).
      // Never trust client-editable user_metadata for authorization.
      final roleRow = await _client
          .from('admin_users')
          .select('role, is_active, display_name')
          .eq('user_id', user.id)
          .maybeSingle();

      if (roleRow == null || roleRow['is_active'] != true) {
        await _client.auth.signOut();
        _setSession(null);
        if (throwOnDenied) {
          throw Exception(
            'Access denied: this account does not have active administrator permissions.',
          );
        }
        return null;
      }

      final email = user.email ?? fallbackEmail ?? '';
      final displayName = (roleRow['display_name'] as String?)?.trim();
      final verified = AdminSession(
        userId: user.id,
        email: email,
        displayName: (displayName != null && displayName.isNotEmpty)
            ? displayName
            : (email.isNotEmpty ? email : 'Administrator'),
        role: roleRow['role'] == 'admin' ? AdminRole.admin : AdminRole.editor,
        isLocalPreview: false,
      );
      _setSession(verified);
      return verified;
    } catch (_) {
      if (throwOnDenied) rethrow;
      _setSession(null);
      return null;
    }
  }

  @override
  Future<AdminSession?> restoreSession() async {
    final active = _client.auth.currentSession;
    final user = active?.user;
    if (active == null || user == null) {
      _setSession(null);
      return null;
    }
    return _verifyAndSetAdminSession(user);
  }

  @override
  Future<AdminSession> signIn({
    required String email,
    required String password,
  }) async {
    final res = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = res.user;
    if (user == null) {
      throw Exception('Authentication failed.');
    }

    final verified = await _verifyAndSetAdminSession(
      user,
      fallbackEmail: email.trim(),
      throwOnDenied: true,
    );
    if (verified == null) {
      throw Exception('Authentication failed.');
    }
    return verified;
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
    _setSession(null);
  }

  @override
  Future<void> dispose() async {
    await _authSub?.cancel();
    await _controller.close();
  }
}
