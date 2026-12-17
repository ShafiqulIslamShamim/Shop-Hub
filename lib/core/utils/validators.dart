class Validators {
  static String? requiredField(String? value, [String label = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty)
      return 'Phone number is required';
    if (value.trim().length < 8) return 'Enter a valid phone number';
    return null;
  }

  static String? positiveNumber(String? value, [String label = 'Amount']) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0) return 'Enter a valid $label';
    return null;
  }

  /// Returns true when [value] points to an ImgBB viewer webpage (`ibb.co/...`)
  /// rather than a direct image file (`i.ibb.co/...`).
  static bool isImgBbViewerUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null) return false;
    final host = uri.host.toLowerCase();
    return host == 'ibb.co' || host == 'www.ibb.co';
  }

  static String? url(String? value) {
    if (value == null || value.trim().isEmpty) return 'Image URL is required';
    final trimmed = value.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.host.isEmpty ||
        !uri.hasAbsolutePath ||
        !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return 'Enter a valid http/https URL';
    }
    if (isImgBbViewerUrl(trimmed)) {
      return 'Use the ImgBB Direct link (i.ibb.co/...), not the page link';
    }
    return null;
  }
}
