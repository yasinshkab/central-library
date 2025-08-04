class AppValidators {
  static String? searchValidator(String? value, {int minLength = 5}) {
    if (value == null || value.trim().length < minLength) {
      return 'يجب إدخال أكثر من $minLength أحرف للبحث';
    }
    return null;
  }
  
  static String? requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال $fieldName';
    }
    return null;
  }
}