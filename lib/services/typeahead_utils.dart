import '../models/thesis.dart';
import '../controllers/thesis_controller.dart';

List<University> universitySuggestions(
  String search,
  ThesisController controller,
) {
  final query = normalizeArabic(search.trim());
  if (query.isEmpty) {
    return controller.universities;
  }
  final filtered =
      controller.universities.where((university) {
        final name = normalizeArabic(university.name.trim());
        return name.contains(query) ||
            name.toLowerCase().contains(query.toLowerCase());
      }).toList();
  return filtered;
}

List<Specialization> specializationSuggestions(
  String search,
  ThesisController controller,
) {
  final query = normalizeArabic(search.trim());
  if (query.isEmpty) {
    return controller.specializations;
  }
  final filtered =
      controller.specializations.where((specialization) {
        final name = normalizeArabic(specialization.name.trim());
        return name.contains(query) ||
            name.toLowerCase().contains(query.toLowerCase());
      }).toList();
  return filtered;
}
