import 'package:material_ui/material_ui.dart';

import '../core/utils/form_validators.dart';

class AuthUser {
  const AuthUser({
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.createdAt,
  });

  final String fullName;
  final String email;
  final String mobileNumber;
  final DateTime createdAt;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class AuthResult {
  const AuthResult({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;
}

class _StoredAccount {
  const _StoredAccount({
    required this.user,
    required this.passwordDigest,
  });

  final AuthUser user;
  final String passwordDigest;
}

/// Local demo authentication state manager for Visit Notes 2.0.
/// Note: Stores hashed credentials in memory only; connect to a secure backend
/// before shipping multi-user production authentication.
class AuthService extends ChangeNotifier {
  final List<_StoredAccount> _accounts = [];
  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;

  String _digest(String rawPassword, String emailKey) {
    final input = 'vn2::$emailKey::$rawPassword';
    var hash = 0x811c9dc5;
    for (final codeUnit in input.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  _StoredAccount? _findByIdentifier(String identifier) {
    final trimmed = identifier.trim().toLowerCase();
    final normalizedPhone = FormValidators.normalizeMobile(trimmed);

    for (final account in _accounts) {
      if (account.user.email.toLowerCase() == trimmed) {
        return account;
      }
      if (normalizedPhone.length == 10 &&
          account.user.mobileNumber == normalizedPhone) {
        return account;
      }
    }
    return null;
  }

  AuthResult register({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
  }) {
    final cleanName = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanMobile = FormValidators.normalizeMobile(mobileNumber);

    for (final account in _accounts) {
      if (account.user.email.toLowerCase() == cleanEmail) {
        return const AuthResult(
          success: false,
          message: 'An account with this email address already exists.',
        );
      }
      if (account.user.mobileNumber == cleanMobile) {
        return const AuthResult(
          success: false,
          message: 'An account with this mobile number already exists.',
        );
      }
    }

    final user = AuthUser(
      fullName: cleanName,
      email: cleanEmail,
      mobileNumber: cleanMobile,
      createdAt: DateTime.now(),
    );

    _accounts.add(
      _StoredAccount(
        user: user,
        passwordDigest: _digest(password, cleanEmail),
      ),
    );
    _currentUser = user;
    notifyListeners();

    return AuthResult(
      success: true,
      message: 'Welcome, ${user.fullName}! Your account is ready.',
    );
  }

  AuthResult login({
    required String identifier,
    required String password,
  }) {
    final account = _findByIdentifier(identifier);
    if (account == null) {
      return const AuthResult(
        success: false,
        message: 'No account found with that email or mobile number. '
            'Please register first.',
      );
    }

    final candidateDigest = _digest(password, account.user.email.toLowerCase());
    if (candidateDigest != account.passwordDigest) {
      return const AuthResult(
        success: false,
        message: 'Incorrect password. Please try again or reset it.',
      );
    }

    _currentUser = account.user;
    notifyListeners();

    return AuthResult(
      success: true,
      message: 'Welcome back, ${account.user.fullName}!',
    );
  }

  AuthResult requestPasswordReset(String identifier) {
    final trimmed = identifier.trim();
    final masked = trimmed.contains('@')
        ? _maskEmail(trimmed)
        : _maskMobile(FormValidators.normalizeMobile(trimmed));
    return AuthResult(
      success: true,
      message: 'If an account matches, reset instructions have been sent to $masked.',
    );
  }

  void logout() {
    if (_currentUser == null) return;
    _currentUser = null;
    notifyListeners();
  }

  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts.first;
    final visible = name.length <= 2 ? name[0] : name.substring(0, 2);
    return '$visible***@${parts.last}';
  }

  String _maskMobile(String mobile) {
    if (mobile.length < 4) return mobile;
    return '••••••${mobile.substring(mobile.length - 4)}';
  }
}
