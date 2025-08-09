import 'package:bookss/core/thesis_api_service.dart';
import 'package:bookss/models/thesis.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

class HomePageController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController universityController = TextEditingController();
  TextEditingController specializationController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  RxList<Thesis> searchResults = <Thesis>[].obs;
  RxInt totalResults = 0.obs;
  RxInt currentPage = 1.obs;
  RxInt lastPage = 1.obs;
  Map<int, List<Thesis>> pageCache = {};

  Rxn<University> selectedUniversity = Rxn<University>();
  Rxn<Specialization> selectedSpecialization = Rxn<Specialization>();
  RxnString searchWarning = RxnString();
  RxString searchMode = 'title'.obs;
  RxString degreeType = 'Master'.obs;
  RxBool isSearching = false.obs;
  Timer? _debounceTimer;
  DateTime? _lastRequestTime;
  static const int _minRequestInterval = 1000; // 1 second
  static int _activeRequests = 0;
  static const int _maxConcurrentRequests = 3;

  Future<void> onSearch({
    int page = 1,
    ScrollController? scrollController,
  }) async {
    // DoS Prevention: Rate limiting
    final now = DateTime.now();
    if (_lastRequestTime != null &&
        now.difference(_lastRequestTime!).inMilliseconds <
            _minRequestInterval) {
      return;
    }

    // DoS Prevention: Concurrent request limiting
    if (_activeRequests >= _maxConcurrentRequests) {
      searchWarning.value = 'طلبات كثيرة جداً، يرجى الانتظار.';
      return;
    }

    _lastRequestTime = now;

    // Clear cache when search parameters change (except for pagination)
    if (page == 1) {
      pageCache.clear();
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(
      const Duration(milliseconds: 300),
      () => _performSearch(page: page, scrollController: scrollController),
    );
  }

  Future<void> _performSearch({
    int page = 1,
    ScrollController? scrollController,
  }) async {
    String query = _validateInput(searchController.text.trim());

    _activeRequests++;
    searchWarning.value = null;

    if (scrollController?.hasClients == true) {
      scrollController!.animateTo(
        0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }

    bool hasQuery = query.isNotEmpty;
    bool hasUniversity = selectedUniversity.value != null;
    bool hasSpecialization = selectedSpecialization.value != null;

    print('Search validation - Query: "$query", HasQuery: $hasQuery');
    print(
      'University: ${selectedUniversity.value?.name} (ID: ${selectedUniversity.value?.id}), HasUniversity: $hasUniversity',
    );
    print(
      'Specialization: ${selectedSpecialization.value?.name} (ID: ${selectedSpecialization.value?.id}), HasSpecialization: $hasSpecialization',
    );

    // Allow search if: has query OR (has university AND specialization)
    if (!hasQuery && !(hasUniversity && hasSpecialization)) {
      searchWarning.value = 'يرجى إدخال عنوان أو اختيار جامعة وتخصص للبحث.';
      print('Search blocked - validation failed');
      return;
    }

    print('Search allowed - proceeding with search');

    if (pageCache.containsKey(page)) {
      searchResults.value = pageCache[page]!;
      currentPage.value = page;
      return;
    }

    try {
      isSearching.value = true;
      final api = ThesisApiService();
      int degreeId =
          degreeType.value == 'Phd'
              ? 1
              : (degreeType.value == 'Master' ? 3 : 0);

      final result = await api.mainsearch(
        hasQuery ? query : '',
        searchMode.value,
        selectedUniversity.value?.id,
        selectedSpecialization.value?.id,
        degreeId,
        page: page,
      );

      final theses = result['theses'] as List<Thesis>;
      final pagination = result['pagination'] as Map<String, dynamic>?;

      searchResults.value = theses;
      currentPage.value = pagination?['current_page'] ?? 1;
      lastPage.value = pagination?['last_page'] ?? 1;
      totalResults.value = pagination?['total'] ?? theses.length;
      pageCache[page] = theses;

      if (theses.isEmpty) {
        searchWarning.value = 'لم يتم العثور على نتائج.';
      }
    } catch (e) {
      searchWarning.value = 'حدث خطأ أثناء البحث. حاول مرة أخرى.';
      searchResults.clear();
      totalResults.value = 0;
      currentPage.value = 1;
      lastPage.value = 1;
    } finally {
      isSearching.value = false;
      _activeRequests--;
    }
  }

  String _validateInput(String input) {
    // DoS Prevention: Limit input length
    if (input.length > 100) {
      input = input.substring(0, 100);
    }
    // Sanitize dangerous characters
    return input.replaceAll(RegExp(r'[<>"\;%;()&+\[\]{}|\\^~`]'), '').trim();
  }

  void clearFilters() {
    searchController.clear();
    universityController.clear();
    specializationController.clear();
    selectedUniversity.value = null;
    selectedSpecialization.value = null;
    searchResults.clear();
    searchWarning.value = null;
    degreeType.value = 'Master';
    totalResults.value = 0;
    currentPage.value = 1;
    lastPage.value = 1;
    pageCache.clear();
  }
}
