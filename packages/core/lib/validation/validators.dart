/// Pure form validators shared by the mobile and admin apps.
/// Each returns an error message, or null when the value is valid.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final RegExp _phone = RegExp(r'^(\+91[\s-]?)?[6-9]\d{9}$');
  static final RegExp _gst =
      RegExp(r'^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$');
  static final RegExp _pan = RegExp(r'^[A-Z]{5}\d{4}[A-Z]$');

  static String? required(String? value, [String label = 'This field']) =>
      (value == null || value.trim().isEmpty) ? '$label is required' : null;

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    return _email.hasMatch(v) ? null : 'Enter a valid email address';
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Use at least 8 characters';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    return value == original ? null : 'Passwords do not match';
  }

  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Full name is required';
    return v.length < 2 ? 'Enter your full name' : null;
  }

  /// Optional Indian mobile number (10 digits, optional +91).
  static String? optionalPhone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    return _phone.hasMatch(v) ? null : 'Enter a valid 10-digit mobile number';
  }

  static String? requiredPhone(String? value) =>
      (value == null || value.trim().isEmpty)
          ? 'Phone number is required'
          : optionalPhone(value);

  static String? gstNumber(String? value) {
    final v = value?.trim().toUpperCase() ?? '';
    if (v.isEmpty) return null; // optional
    return _gst.hasMatch(v) ? null : 'Enter a valid 15-character GSTIN';
  }

  static String? panNumber(String? value) {
    final v = value?.trim().toUpperCase() ?? '';
    if (v.isEmpty) return 'PAN is required';
    return _pan.hasMatch(v) ? null : 'Enter a valid PAN (e.g. ABCDE1234F)';
  }

  static String? otp(String? value) {
    final v = value?.trim() ?? '';
    return RegExp(r'^\d{6}$').hasMatch(v) ? null : 'Enter the 6-digit code';
  }
}
