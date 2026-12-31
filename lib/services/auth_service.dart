import 'package:material_ui/material_ui.dart';

import '../core/utils/form_validators.dart';

class AppLanguageOption {
  const AppLanguageOption({
    required this.name,
    required this.nativeName,
    required this.code,
  });

  final String name;
  final String nativeName;
  final String code;
}

class AuthUser {
  const AuthUser({
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.createdAt,
    this.avatarPresetIndex = 0,
  });

  final String fullName;
  final String email;
  final String mobileNumber;
  final DateTime createdAt;
  final int avatarPresetIndex;

  AuthUser copyWith({
    String? fullName,
    String? email,
    String? mobileNumber,
    DateTime? createdAt,
    int? avatarPresetIndex,
  }) {
    return AuthUser(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      createdAt: createdAt ?? this.createdAt,
      avatarPresetIndex: avatarPresetIndex ?? this.avatarPresetIndex,
    );
  }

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
  _StoredAccount({
    required this.user,
    required this.passwordDigest,
  });

  AuthUser user;
  final String passwordDigest;
}

/// Local demo authentication & profile manager for Visit Notes 2.0.
/// Stores hashed credentials in memory only; connect to a secure backend
/// before shipping multi-user production authentication.
class AuthService extends ChangeNotifier {
  static const List<AppLanguageOption> supportedLanguages = [
    AppLanguageOption(name: 'English', nativeName: 'English', code: 'en'),
    AppLanguageOption(name: 'Tamil', nativeName: 'தமிழ்', code: 'ta'),
    AppLanguageOption(name: 'Hindi', nativeName: 'हिन्दी', code: 'hi'),
    AppLanguageOption(name: 'Telugu', nativeName: 'తెలుగు', code: 'te'),
    AppLanguageOption(name: 'Malayalam', nativeName: 'മലയാളം', code: 'ml'),
    AppLanguageOption(name: 'Kannada', nativeName: 'ಕನ್ನಡ', code: 'kn'),
  ];

  final List<_StoredAccount> _accounts = [];
  AuthUser? _currentUser;
  String _selectedLanguage = 'English';

  AuthUser? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  String get selectedLanguage => _selectedLanguage;

  AppLanguageOption get selectedLanguageOption => supportedLanguages.firstWhere(
        (lang) => lang.name == _selectedLanguage,
        orElse: () => supportedLanguages.first,
      );

  void setLanguage(String languageName) {
    if (_selectedLanguage == languageName) return;
    _selectedLanguage = languageName;
    notifyListeners();
  }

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

  AuthResult updateProfile({
    required String fullName,
    required String email,
    required String mobileNumber,
    required int avatarPresetIndex,
  }) {
    final current = _currentUser;
    if (current == null) {
      return const AuthResult(
        success: false,
        message: 'Please sign in first to update your profile.',
      );
    }

    final cleanName = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanMobile = FormValidators.normalizeMobile(mobileNumber);

    for (final account in _accounts) {
      final isSelf = account.user.email == current.email &&
          account.user.createdAt == current.createdAt;
      if (isSelf) continue;

      if (account.user.email.toLowerCase() == cleanEmail) {
        return const AuthResult(
          success: false,
          message: 'That email address is already linked to another account.',
        );
      }
      if (account.user.mobileNumber == cleanMobile) {
        return const AuthResult(
          success: false,
          message: 'That mobile number is already linked to another account.',
        );
      }
    }

    final updated = current.copyWith(
      fullName: cleanName,
      email: cleanEmail,
      mobileNumber: cleanMobile,
      avatarPresetIndex: avatarPresetIndex,
    );

    for (final account in _accounts) {
      if (account.user.email == current.email &&
          account.user.createdAt == current.createdAt) {
        account.user = updated;
        break;
      }
    }

    _currentUser = updated;
    notifyListeners();

    return const AuthResult(
      success: true,
      message: 'Profile updated successfully.',
    );
  }

  void updateAvatar(int presetIndex) {
    final current = _currentUser;
    if (current == null) return;
    final updated = current.copyWith(avatarPresetIndex: presetIndex);
    for (final account in _accounts) {
      if (account.user.email == current.email &&
          account.user.createdAt == current.createdAt) {
        account.user = updated;
        break;
      }
    }
    _currentUser = updated;
    notifyListeners();
  }

  AuthResult requestPasswordReset(String identifier) {
    final trimmed = identifier.trim();
    final masked = trimmed.contains('@')
        ? _maskEmail(trimmed)
        : _maskMobile(FormValidators.normalizeMobile(trimmed));
    return AuthResult(
      success: true,
      message:
          'If an account matches, reset instructions have been sent to $masked.',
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
