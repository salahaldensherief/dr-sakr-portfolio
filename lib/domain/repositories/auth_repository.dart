import '../entities/admin_session.dart';

abstract class AuthRepository {
  bool get isCloudAuth;
  AdminSession? get currentSession;
  Stream<AdminSession?> get sessionChanges;

  Future<AdminSession?> restoreSession();

  Future<AdminSession> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> dispose();
}
