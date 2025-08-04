// import 'package:bookss/controllers/home_controller.dart';
// import 'package:bookss/controllers/thesis_controller.dart';
// import 'package:bookss/view/sections/recently_added.dart';
// import 'package:bookss/view/sections/search_section.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../models/thesis.dart';

// typedef SaveCallback = void Function(Thesis thesis);
// typedef IsSavedCallback = bool Function(Thesis thesis);

// class HomePage extends StatelessWidget {
//   final SaveCallback onSave;
//   final IsSavedCallback isSaved;
//   final List<Thesis> savedTheses;
//   final List<Thesis> allTheses;

//   const HomePage({
//     super.key,
//     required this.onSave,
//     required this.isSaved,
//     required this.savedTheses,
//     required this.allTheses,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final homeController = Get.put(HomePageController());
//     final thesisController = Get.put(ThesisController());

//     // Initialize data
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       thesisController.fetchUniversitiesWithSpecializationsAndSet();
//       thesisController.fetchThesesOnDemand();
//       thesisController.loadSavedTheses();
//     });

//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: GestureDetector(
//         onTap: () => FocusScope.of(context).unfocus(),
//         child: Scaffold(
//           body: SingleChildScrollView(
//             controller: homeController.scrollController,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.only(top: 140, right: 12, left: 12),
//                   child: Obx(() => SearchSection(
//                     isSearching: homeController.isSearching.value,
//                     searchController: homeController.searchController,
//                     universityController: homeController.universityController,
//                     specializationController: homeController.specializationController,
//                     degreeType: homeController.degreeType.value,
//                     searchMode: homeController.searchMode.value,
//                     searchWarning: homeController.searchWarning.value,
//                     searchResults: homeController.searchResults,
//                     onSearchModeChanged: (mode) => homeController.searchMode.value = mode,
//                     onDegreeTypeChanged: (type) => homeController.degreeType.value = type,
//                     onSearch: () => homeController.onSearch(),
//                     onClearFilters: homeController.clearFilters,
//                     onUniversitySelected: (uni) => homeController.selectedUniversity.value = uni,
//                     onSpecializationSelected: (spec) => homeController.selectedSpecialization.value = spec,
//                     controller: thesisController,
//                   )),
//                 ),
//                 const SizedBox(height: 20),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: RecentlyAdded(
//                     controller: thesisController,
//                     isSaved: isSaved,
//                     onSave: onSave,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
