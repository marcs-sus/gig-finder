final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final RegExp _e164Pattern = RegExp(r'^\+[1-9]\d{7,14}$');

/// Form validators shared by the auth, profile, and gig forms.
class Validators {
  const Validators._();

  static String? required(
    String? value, {
    String message = 'This field is required.',
  }) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? name(String? value) {
    return required(value, message: 'Enter your name.');
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your email.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter your password.';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? phone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your phone number.';
    }
    if (!_e164Pattern.hasMatch(trimmed)) {
      return 'Use E.164 format, for example +5547999999999.';
    }
    return null;
  }

  static String? city(String? value) {
    return required(value, message: 'Enter your city.');
  }

  static String? title(String? value) {
    return required(value, message: 'Enter a title.');
  }

  static String? description(String? value) {
    return required(value, message: 'Enter a description.');
  }
}
