import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

enum UserRole { admin, member }

class AppUser {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'role': role.name,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
        role: UserRole.values.firstWhere(
          (r) => r.name == json['role'],
          orElse: () => UserRole.member,
        ),
      );
}

class AuthService {
  static const _sessionKey = 'auth_session_user';
  static const _salt = 'oakridge_maint_2026_salt';

  final List<AppUser> _users = [
    AppUser(
      id: 'u_admin',
      name: 'Community Admin',
      email: 'admin@oakridge.org',
      passwordHash: hashPassword('admin123'),
      role: UserRole.admin,
    ),
    AppUser(
      id: 'u_member',
      name: 'Alex Rivera',
      email: 'member@oakridge.org',
      passwordHash: hashPassword('member123'),
      role: UserRole.member,
    ),
  ];

  static String hashPassword(String password) {
    final bytes = utf8.encode('$_salt:$password');
    int hash = 0x811c9dc5;
    for (final b in bytes) {
      hash ^= b;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return base64Encode(utf8.encode('${hash.toRadixString(16)}:${bytes.length}'));
  }

  Future<AppUser?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<AppUser?> login(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    final hashed = hashPassword(password);
    final match = _users.where(
      (u) => u.email.toLowerCase() == normalized && u.passwordHash == hashed,
    );
    if (match.isEmpty) return null;
    final user = match.first;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(user.toJson()));
    return user;
  }

  Future<AppUser?> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_users.any((u) => u.email.toLowerCase() == normalized)) {
      return null;
    }
    final user = AppUser(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      email: normalized,
      passwordHash: hashPassword(password),
      role: role,
    );
    _users.add(user);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(user.toJson()));
    return user;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
