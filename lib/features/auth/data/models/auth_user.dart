import 'package:equatable/equatable.dart';

/// The signed-in user as returned by the API (never contains the password).
enum UserRole { regular, pro, admin }

class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.email,
    required this.nickname,
    this.providers = const [],
    this.role = UserRole.regular,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final providers = json['providers'];
    return AuthUser(
      id: (json['id'] as num).toInt(),
      email: json['email'] as String,
      nickname: json['nickname'] as String,
      providers: providers is List ? providers.whereType<String>().toList() : const [],
      role: UserRole.values.firstWhere(
        (role) => role.name == json['role'],
        orElse: () => UserRole.regular,
      ),
    );
  }

  final int id;
  final String email;

  /// Display name. Not unique: several users can share a nickname.
  final String nickname;

  /// How the account can sign in: `password`, `google`.
  final List<String> providers;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;
  bool get isPro => role == UserRole.pro;
  bool get usesGoogle => providers.contains('google');

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'nickname': nickname,
        'providers': providers,
        'role': role.name,
      };

  @override
  List<Object?> get props => [id, email, nickname, providers, role];
}
