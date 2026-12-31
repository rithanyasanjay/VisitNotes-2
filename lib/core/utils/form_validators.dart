class PasswordStrength {
  const PasswordStrength({
    required this.score,
    required this.label,
  });

  final double score;
  final String label;
}

abstract final class FormValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
  );

  static String digitsOnly(String input) =>
      input.replaceAll(RegExp(r'[^0-9]'), '');

  static String normalizeMobile(String input) {
    final digits = digitsOnly(input);
    if (digits.length == 12 && digits.startsWith('91')) {
      return digits.substring(2);
    }
    if (digits.length == 11 && digits.startsWith('0')) {
      return digits.substring(1);
    }
    return digits;
  }

  static String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (!RegExp(r"^[a-zA-Z\s\.\-']+$").hasMatch(trimmed)) {
      return 'Please enter a valid name';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? mobile(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your mobile number';
    }
    final normalized = normalizeMobile(trimmed);
    if (normalized.length != 10) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? emailOrMobile(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your email address or mobile number';
    }
    if (trimmed.contains('@')) {
      return _emailRegex.hasMatch(trimmed)
          ? null
          : 'Please enter a valid email address';
    }
    final normalized = normalizeMobile(trimmed);
    if (normalized.length == 10) {
      return null;
    }
    return 'Enter a valid email or 10-digit mobile number';
  }

  static String? password(String? value, {bool enforceRules = true}) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please enter your password';
    }
    if (raw.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (enforceRules) {
      final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(raw);
      final hasDigit = RegExp(r'[0-9]').hasMatch(raw);
      if (!hasLetter || !hasDigit) {
        return 'Include at least one letter and one number';
      }
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please confirm your password';
    }
    if (raw != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  static PasswordStrength evaluatePassword(String password) {
    if (password.isEmpty) {
      return const PasswordStrength(score: 0, label: '');
    }
    var points = 0;
    if (password.length >= 8) points++;
    if (RegExp(r'[A-Z]').hasMatch(password)) points++;
    if (RegExp(r'[0-9]').hasMatch(password)) points++;
    if (RegExp(r'[^a-zA-Z0-9]').hasMatch(password) || password.length >= 12) {
      points++;
    }

    switch (points) {
      case 0:
      case 1:
        return const PasswordStrength(score: 0.25, label: 'Weak');
      case 2:
        return const PasswordStrength(score: 0.50, label: 'Fair');
      case 3:
        return const PasswordStrength(score: 0.75, label: 'Good');
      default:
        return const PasswordStrength(score: 1.0, label: 'Strong');
    }
  }
}
