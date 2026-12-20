/// Form validation rules shared by the login form and the city search form.
class Validators {
  const Validators._();

  /// Requires the user to type at least [minLength] characters.
  static String? requiredText(
    String? value, {
    required String fieldName,
    int minLength = 2,
  }) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please enter your $fieldName';
    }
    if (text.length < minLength) {
      return 'The $fieldName must be at least $minLength characters';
    }
    return null;
  }

  /// City names are letters only, so numbers and symbols are rejected early
  /// instead of being sent to the API.
  static String? cityName(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter a city name, for example Cairo';
    }
    if (text.length < 2) {
      return 'That city name is too short';
    }
    if (!RegExp(r'^[a-zA-Z\u0600-\u06FF\s-]+$').hasMatch(text)) {
      return 'Use letters only, no numbers or symbols';
    }
    return null;
  }
}
