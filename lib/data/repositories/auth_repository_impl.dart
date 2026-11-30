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
  Future<AdminSession> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().toLowerCase() != previewEmail || password != previewPassword) {
      throw Exception('Invalid preview credentials.');
    }
    _session = const AdminSession(
      userId: 'local-preview-admin',
      email: previewEmail,
      displayName: 'Dr. Muhammad Magdy Sakr',
      role: AdminRole.admin,
      isLocalPreview: true,
    );
    _controller.add(_session);
    return _session!;
  }

  @override
  Future<void> signOut() async {
    _session = null;
    _controller.add(null);
  }
}

/// Production Supabase Auth repository that validates active membership in `public.admin_users`.
/// Never relies on client-editable user_metadata for admin authorization.
class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client;
  final StreamController<AdminSession?> _controller = StreamController<AdminSession?>.broadcast();
  AdminSession? _session;

  SupabaseAuthRepository(this._client);

  @override
  bool get isCloudAuth => true;

  @override
  AdminSession? get currentSession => _session;

  @override
  Stream<AdminSession?> get sessionChanges => _controller.stream;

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

    // Verify trusted role row in public.admin_users (enforced by RLS)
    final roleRow = await _client
        .from('admin_users')
        .select('role, is_active, display_name')
        .eq('user_id', user.id)
        .maybeSingle();

    if (roleRow == null || roleRow['is_active'] != true) {
      await _client.auth.signOut();
      throw Exception('Access denied: this account does not have active administrator permissions.');
    }

    _session = AdminSession(
      userId: user.id,
      email: user.email ?? email,
      displayName: (roleRow['display_name'] as String?)?.isNotEmpty == true
          ? roleRow['display_name'] as String
          : (user.email ?? 'Administrator'),
      role: roleRow['role'] == 'admin' ? AdminRole.admin : AdminRole.editor,
      isLocalPreview: false,
    );
    _controller.add(_session);
    return _session!;
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
    _session = null;
    _controller.add(null);
  }
}
