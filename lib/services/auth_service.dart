class UserAccount {
  final String fullName;
  final String email;
  final String password;

  const UserAccount({
    required this.fullName,
    required this.email,
    required this.password,
  });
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

/// Penyimpanan akun in-memory untuk proses registrasi dan login.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final List<UserAccount> _accounts = [];

  AuthResult register({
    required String fullName,
    required String email,
    required String password,
  }) {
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
    return AuthResult.ok(account);
  }

  AuthResult login({
    required String email,
    required String password,
  }) {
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
        return AuthResult.ok(account);
      }
    }

    return AuthResult.error('Account not found. Please sign up first.');
  }

  void reset() {
    _accounts.clear();
  }
}
