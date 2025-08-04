import 'package:bookss/core/thesis_api_service.dart';
import 'package:bookss/models/thesis.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePageController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController universityController = TextEditingController();
  TextEditingController specializationController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  RxList<Thesis> searchResults = <Thesis>[].obs;
  int totalResults = 0;
  int currentPage = 1;
  int lastPage = 1;
  Map<int, List<Thesis>> pageCache = {};

  Rxn<University> selectedUniversity = Rxn<University>();
  Rxn<Specialization> selectedSpecialization = Rxn<Specialization>();
  String? searchWarning;
  RxString searchMode = 'title'.obs;
  RxString degreeType = 'Master'.obs;
  RxBool isSearching = false.obs;

  // Future<void> onSearch({int page = 1}) async {
  //   String query = searchController.text.trim();
  //   searchWarning.value = null;

  //   if (scrollController.hasClients) {
  //     scrollController.animateTo(
  //       0,
  //       duration: const Duration(milliseconds: 400),
  //       curve: Curves.easeOut,
  //     );
  //   }

  //   bool canSearchByUniSpec =
  //       query.isEmpty &&
  //       selectedUniversity.value != null &&
  //       selectedSpecialization.value != null;
  //   bool canSearchNormal = query.isNotEmpty;

  //   if (!(canSearchNormal || canSearchByUniSpec)) {
  //     _showWarningSnackbar('يرجى إدخال عنوان أو اختيار جامعة وتخصص للبحث.');
  //     return;
  //   }

  //   if (pageCache.containsKey(page)) {
  //     searchResults.value = pageCache[page]!;
  //     currentPage = page;
  //     return;
  //   }

  //   try {
  //     isSearching.value = true;
  //     final api = ThesisApiService();
  //     int degreeId =
  //         degreeType.value == 'Phd'
  //             ? 1
  //             : (degreeType.value == 'Master' ? 3 : 0);

  //     final result = await api.mainsearch(
  //       canSearchByUniSpec ? '' : query,
  //       searchMode.value,
  //       selectedUniversity.value?.id,
  //       selectedSpecialization.value?.id,
  //       degreeId,
  //       page: page,
  //     );

  //     final theses = result['theses'] as List<Thesis>;
  //     final pagination = result['pagination'] as Map<String, dynamic>?;

  //     searchResults.value = theses;
  //     currentPage.value = pagination?['current_page'] ?? 1;
  //     lastPage.value = pagination?['last_page'] ?? 1;
  //     totalResults.value = pagination?['total'] ?? theses.length;
  //     pageCache[page] = theses;

  //     if (theses.isEmpty) {
  //       _showFailureSnackbar('لم يتم العثور على نتائج.');
  //     }
  //   } catch (e) {
  //     searchWarning.value = 'حدث خطأ أثناء البحث. حاول مرة أخرى.';
  //     searchResults.clear();
  //     totalResults = 0;
  //     currentPage = 1;
  //     lastPage= 1;
  //   } finally {
  //     isSearching.value = false;
  //   }
  // }

  void clearFilters() {
    searchController.clear();
    universityController.clear();
    specializationController.clear();
    selectedUniversity.value = null;
    selectedSpecialization.value = null;
    searchResults.clear();
    searchWarning = null;
    pageCache.clear();
  }

  void _showWarningSnackbar(String message) {
    Get.showSnackbar(
      GetSnackBar(
        title: 'تحذير',
        message: message,
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showFailureSnackbar(String message) {
    Get.showSnackbar(
      GetSnackBar(
        title: 'تم البحث',
        message: message,
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.red,
      ),
    );
  }
}
