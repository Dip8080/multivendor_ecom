import 'package:equatable/equatable.dart';

/// Backend account roles returned by the Bazaarly API.
enum UserRole {
  user('user'),
  admin('admin');

  const UserRole(this.apiValue);

  final String apiValue;

  static UserRole fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'admin':
        return UserRole.admin;
      case 'user':
      default:
        return UserRole.user;
    }
  }
}

/// Pure domain representation of an authenticated or directory user.
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final DateTime createdAt;

  bool get isAdmin => role == UserRole.admin;

  /// Single uppercase initial displayed inside Figma `Account / Avatar`.
  String get initial {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) {
      return trimmed[0].toUpperCase();
    }
    final emailTrimmed = email.trim();
    if (emailTrimmed.isNotEmpty) {
      return emailTrimmed[0].toUpperCase();
    }
    return 'B';
  }

  @override
  List<Object?> get props => [id, name, email, role, createdAt];
}
