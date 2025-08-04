import 'package:bookss/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../../models/thesis.dart';
import '../../controllers/thesis_controller.dart';
import '../../core/typeahead_utils.dart';

class SearchSection extends StatelessWidget {
  final TextEditingController searchController;
  final TextEditingController universityController;
  final TextEditingController specializationController;
  final Function(String) onDegreeTypeChanged;
  final String degreeType;
  final String searchMode;
  final String? searchWarning;
  final List<Thesis> searchResults;
  final bool isSearching;
  final Function(String) onSearchModeChanged;
  final Function() onSearch;
  final Function() onClearFilters;
  final Function(University) onUniversitySelected;
  final Function(Specialization) onSpecializationSelected;
  final ThesisController controller;
  const SearchSection({
    super.key,
    required this.searchController,
    required this.universityController,
    required this.specializationController,
    required this.degreeType,
    required this.onDegreeTypeChanged,
    required this.searchMode,
    required this.searchWarning,
    required this.searchResults,
    required this.isSearching,
    required this.onSearchModeChanged,
    required this.onSearch,
    required this.onClearFilters,
    required this.onUniversitySelected,
    required this.onSpecializationSelected,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search mode switch
            Container(
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onSearchModeChanged('title'),
                      child: Container(
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              searchMode == 'title'
                                  ? AppColors.primary
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'بحث بالعنوان',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                searchMode == 'title'
                                    ? Colors.white
                                    : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onSearchModeChanged('author'),
                      child: Container(
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              searchMode == 'author'
                                  ? AppColors.primary
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'بحث بالمؤلف',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                searchMode == 'author'
                                    ? Colors.white
                                    : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Search field
            TextField(
              controller: searchController,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText:
                    searchMode == 'title'
                        ? 'ابحث بعنوان الرسالة ...'
                        : 'ابحث باسم المؤلف ...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppColors.cardBackground,
              ),
              onSubmitted: (_) => onSearch(),
            ),
            const SizedBox(height: 16),
            // Degree switch (styled like search mode switch, using string)
            Container(
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onDegreeTypeChanged('Master'),
                      child: Container(
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              degreeType == 'Master'
                                  ? AppColors.primary
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'ماجستير',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                degreeType == 'Master'
                                    ? Colors.white
                                    : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  Expanded(
                    child: GestureDetector(
                      onTap: () => onDegreeTypeChanged('Phd'),
                      child: Container(
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              degreeType == 'Phd'
                                  ? AppColors.primary
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'دكتوراه',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                degreeType == 'Phd'
                                    ? Colors.white
                                    : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // University typeahead
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 0),
              child: TypeAheadField<University>(
                builder: (context, ignored, focusNode) {
                  return TextField(
                    controller: universityController,
                    focusNode: focusNode,
                    enabled: controller.universities.isNotEmpty,
                    decoration: InputDecoration(
                      labelText: 'الجامعة',
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color.fromARGB(255, 56, 56, 56),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: AppColors.cardBackground,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                  );
                },
                controller: universityController,
                suggestionsCallback:
                    (search) => universitySuggestions(search, controller),
                itemBuilder: (context, University suggestion) {
                  return ListTile(
                    tileColor: Colors.blue.shade50,
                    title: Text(
                      suggestion.name,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                },
                onSelected: onUniversitySelected,
              ),
            ),
            const SizedBox(height: 12),
            // Specialization typeahead
            TypeAheadField<Specialization>(
              builder: (context, ignored, focusNode) {
                return TextField(
                  controller: specializationController,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    labelText: 'تخصصات',
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color.fromARGB(255, 56, 56, 56),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: AppColors.cardBackground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                );
              },
              controller: specializationController,
              suggestionsCallback:
                  (search) => specializationSuggestions(search, controller),
              itemBuilder: (context, Specialization suggestion) {
                return ListTile(
                  tileColor: Colors.blue.shade50,

                  title: Text(suggestion.name),
                  onTap: () => onSpecializationSelected(suggestion),
                );
              },
              onSelected: onSpecializationSelected,
            ),
            const SizedBox(height: 16),
            // Search button with loading
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: isSearching ? null : onSearch,
                child:
                    isSearching
                        ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                        : const Text(
                          'عرض النتائج',
                          style: TextStyle(color: Colors.white),
                        ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: TextButton(
                onPressed: onClearFilters,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                child: const Text(
                  'مسح الفلاتر',
                  style: TextStyle(fontSize: 15, color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 4),
            if (searchWarning != null) ...[
              const SizedBox(height: 16),
              Center(
                child: Text(
                  searchWarning!,
                  style: const TextStyle(
                    color: Colors.orange,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
