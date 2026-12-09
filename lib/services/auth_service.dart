import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class UserAccount {
  final String fullName;
  final String email;
  final String password;

  const UserAccount({
    required this.fullName,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'email': email,
    'password': password,
  };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
    fullName: (json['fullName'] as String?) ?? '',
    email: (json['email'] as String?) ?? '',
    password: (json['password'] as String?) ?? '',
  );
}

class AuthResult {
  final bool success;
  final String? errorMessage;
  final UserAccount? account;

  const AuthResult._({
    required this.success,
    this.errorMessage,
    this.account,
  });

  factory AuthResult.ok(UserAccount account) =>
      AuthResult._(success: true, account: account);

  factory AuthResult.error(String message) =>
      AuthResult._(success: false, errorMessage: message);
}

/// Penyimpanan akun persisten menggunakan SharedPreferences (Web localStorage / Android / Desktop).
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String _storageKey = 'foodsaver_accounts_v1';

  final List<UserAccount> _accounts = [];
  bool _loaded = false;
  String? _currentUserEmail;

  String? get currentUserEmail => _currentUserEmail;

  void clearCurrentUser() {
    _currentUserEmail = null;
  }

  Future<void> init() async {
    if (_loaded) return;
    _loaded = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _accounts
          ..clear()
          ..addAll(
            decoded.whereType<Map<String, dynamic>>().map(UserAccount.fromJson),
          );
      }
    } catch (_) {
      // Fallback in-memory pada lingkungan test tanpa platform channel.
    }
  }

  Future<void> _saveAccounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_accounts.map((a) => a.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (_) {
      // Abaikan pada lingkungan test tanpa platform channel.
    }
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await init();

    final trimmedName = fullName.trim();
    final normalizedEmail = email.trim().toLowerCase();

    if (trimmedName.isEmpty) {
      return AuthResult.error('Please enter your full name.');
    }
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return AuthResult.error('Please enter a valid email address.');
    }
    if (password.isEmpty) {
      return AuthResult.error('Please enter a password.');
    }

    final alreadyExists = _accounts.any(
      (account) => account.email == normalizedEmail,
    );
    if (alreadyExists) {
      return AuthResult.error('An account with this email already exists.');
    }

    final account = UserAccount(
      fullName: trimmedName,
      email: normalizedEmail,
      password: password,
    );
    _accounts.add(account);
    await _saveAccounts();
    return AuthResult.ok(account);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    await init();

    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return AuthResult.error('Please enter a valid email address.');
    }
    if (password.isEmpty) {
      return AuthResult.error('Please enter your password.');
    }

    for (final account in _accounts) {
      if (account.email == normalizedEmail) {
        if (account.password != password) {
          return AuthResult.error('Incorrect email or password.');
        }
        _currentUserEmail = account.email;
        return AuthResult.ok(account);
      }
    }

    return AuthResult.error('Account not found. Please sign up first.');
  }

  Future<void> reset() async {
    _accounts.clear();
    _loaded = false;
    _currentUserEmail = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {
      // Abaikan pada lingkungan test tanpa platform channel.
    }
  }
}
