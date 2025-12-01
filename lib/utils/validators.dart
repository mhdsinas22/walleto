/// Form validators show friendly messages for the common cases.
class Validators {
  static String? notEmpty(String? value, String field) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required';
    }
    return null;
  }

  static String? positiveNumber(String? value, String field) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required';
    }
    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) {
      return '$field must be greater than 0';
    }
    return null;
  }
}
