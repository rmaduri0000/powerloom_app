class Validators {
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  static String? integer(String? value) {
    if (required(value) != null) return 'Required';
    if (int.tryParse(value!) == null) return 'Enter a valid whole number';
    return null;
  }

  static String? amount(String? value) {
    if (required(value) != null) return 'Required';
    if (double.tryParse(value!) == null) return 'Enter a valid amount';
    return null;
  }

  static String? mobile(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
      return 'Enter 10 digit mobile number';
    }
    return null;
  }

  static String? aadhaar(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^[0-9]{12}$').hasMatch(value.trim())) {
      return 'Enter 12 digit Aadhaar';
    }
    return null;
  }
}
