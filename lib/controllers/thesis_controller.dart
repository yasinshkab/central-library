import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/thesis.dart';
import '../core/thesis_api_service.dart';

class ThesisController extends GetxController {
  final ThesisApiService _api = ThesisApiService();
  SharedPreferences? _prefs;

  // Getter for external access
  ThesisApiService get api => _api;

  var theses = <Thesis>[].obs;
  var universities = <University>[].obs;
  var specializations = <Specialization>[].obs;
  var isLoading = false.obs;
  var error = ''.obs;
  var savedTheses = <Thesis>[].obs;
  @override
  void onInit() {
    _initPrefs();
    fetchUniversitiesAndSpecializations();
    loadSavedTheses();
    super.onInit();
  }

  Future<void> _initPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  void openPdf(BuildContext context, thesis) async {
    final String baseUrl = "https://${ThesisApiService.main}";
    String pdfUrl = thesis.pdfPath;
    pdfUrl = baseUrl + pdfUrl;
    final uri = Uri.parse(pdfUrl);
    await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    print("$uri");
  }

  Future<void> fetchUniversitiesAndSpecializations() async {
    try {
      isLoading.value = true;
      error.value = '';
      universities.value = await _api.fetchUniversities();
      specializations.value = await _api.fetchSpecializations();
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchThesesOnDemand() async {
    try {
      isLoading.value = true;
      error.value = '';
      theses.value = await _api.fetchLatestTheses();
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveThesis(Thesis thesis) async {
    if (savedTheses.any(
      (t) => t.title == thesis.title && t.author == thesis.author,
    )) {
      return;
    }
    savedTheses.add(thesis.copyWith(isSaved: true));
    await _persistSavedTheses();
  }

  Future<void> removeThesis(Thesis thesis) async {
    savedTheses.removeWhere(
      (t) => t.title == thesis.title && t.author == thesis.author,
    );
    await _persistSavedTheses();
  }

  bool isThesisSaved(Thesis thesis) {
    return savedTheses.any(
      (t) => t.title == thesis.title && t.author == thesis.author,
    );
  }

  Future<void> loadSavedTheses() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> saved = prefs.getStringList('saved_theses') ?? [];
    savedTheses.value = saved.map((s) => Thesis.fromJson(s)).toList();
  }

  Future<void> _persistSavedTheses() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> saved = savedTheses.map((t) => t.toJson()).toList();
    await prefs.setStringList('saved_theses', saved);
  }

  //Fetch and set universities with specializations (guests API)
  Future<void> fetchUniversitiesWithSpecializationsAndSet() async {
    const url =
        'https://alalem.c-library.org/api/universities-with-specializations-guests';
    try {
      isLoading.value = true;
      error.value = '';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        // Each item: {id, name, specializations: [String]}
        universities.value =
            data.map((e) => University.fromGuestApi(e)).toList();
      } else {
        error.value = 'Failed: \\${response.statusCode}';
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch a single university (with specializations) by ID from the API
  Future<University?> fetchUniversityById(int id) async {
    final url = 'https://alalem.c-library.org/api/universities/$id';
    try {
      isLoading.value = true;
      error.value = '';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Try both possible API shapes (admin or guests)
        if (data is Map<String, dynamic> &&
            data.containsKey('specializations')) {
          // Admin shape: specializations is a list of objects
          return University.fromMap(data);
        } else if (data is Map<String, dynamic>) {
          // Guests shape: specializations is a list of strings
          return University.fromGuestApi(data);
        }
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
    return null;
  }
}

// Returns a filtered list of universities for DropdownSearch async search
// Future<List<University>> onFind(String? filter) async {
//   if (filter == null || filter.isEmpty) {
//     return universities;
//   }
//   return universities.where((u) => u.name.contains(filter)).toList();
// }

String normalizeArabic(String input) {
  // Remove Arabic diacritics
  final diacritics = RegExp(r'[\u064B-\u0652]');
  // Replace Arabic Alef variants with standard Alef
  return input
      .replaceAll(diacritics, '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll('ٱ', 'ا')
      .replaceAll('ء', '')
      .replaceAll('ـ', '')
      .trim();
}
