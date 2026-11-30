import 'package:equatable/equatable.dart';

enum AdminRole { admin, editor }

class AdminSession extends Equatable {
  final String userId;
  final String email;
  final String displayName;
  final AdminRole role;
  final bool isLocalPreview;

  const AdminSession({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.role,
    required this.isLocalPreview,
  });

  @override
  List<Object?> get props => [userId, email, displayName, role, isLocalPreview];
}
