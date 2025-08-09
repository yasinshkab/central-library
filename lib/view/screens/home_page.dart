import 'package:bookss/controllers/home_controller.dart';
import 'package:bookss/controllers/thesis_controller.dart';
import 'package:bookss/core/utils/respose_nav.dart';
import 'package:bookss/view/sections/recently_added.dart';
import 'package:bookss/view/sections/search_result.dart';
import 'package:bookss/view/widgets/thesis_card.dart';
import 'package:bookss/view/sections/search_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../models/thesis.dart';

typedef SaveCallback = void Function(Thesis thesis);
typedef IsSavedCallback = bool Function(Thesis thesis);

class HomePage extends StatefulWidget {
  final SaveCallback onSave;
  final IsSavedCallback isSaved;
  const HomePage({super.key, required this.onSave, required this.isSaved});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  HomePageController homecontroller = Get.put(HomePageController());

  final ScrollController _scrollController = ScrollController();
  ThesisController controller = Get.find();

  void onSearch({int page = 1}) async {
    await homecontroller.onSearch(
      page: page,
      scrollController: _scrollController,
    );
  }

  final FocusNode _uniFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    controller.fetchUniversitiesWithSpecializationsAndSet();
    controller.fetchThesesOnDemand();
    // controller.loadSavedTheses();
    _uniFocusNode.addListener(() {
      if (_uniFocusNode.hasFocus &&
          homecontroller.universityController.text.isEmpty) {
        homecontroller.universityController.text = ' ';
        Future.delayed(const Duration(milliseconds: 10), () {
          homecontroller.universityController.clear();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Scaffold(
          body: Stack(
            children: [
              SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 140,
                        right: 12,
                        left: 12,
                      ),
                      child: Obx(
                        () => SearchSection(
                          isSearching: homecontroller.isSearching.value,
                          searchController: homecontroller.searchController,
                          universityController:
                              homecontroller.universityController,
                          specializationController:
                              homecontroller.specializationController,
                          degreeType: homecontroller.degreeType.value,
                          searchMode: homecontroller.searchMode.value,
                          searchWarning: homecontroller.searchWarning.value,
                          searchResults: homecontroller.searchResults,
                          onSearchModeChanged: (mode) {
                            homecontroller.searchMode.value = mode;
                          },
                          onDegreeTypeChanged: (type) {
                            homecontroller.degreeType.value = type;
                          },
                          onSearch: () => onSearch(),
                          onClearFilters: () => homecontroller.clearFilters(),
                          onUniversitySelected: (university) async {
                            homecontroller.universityController.text =
                                university.name;
                            homecontroller.selectedSpecialization.value = null;
                            homecontroller.specializationController.clear();
                            homecontroller.selectedUniversity.value =
                                university;
                            homecontroller.pageCache.clear();
                            print(
                              'Selected university: ${university.name} (ID: ${university.id})',
                            );
                            if (university.specializations.isEmpty) {
                              final fetchedUni = await controller
                                  .fetchUniversityById(university.id);
                              homecontroller.selectedUniversity.value =
                                  fetchedUni;
                              homecontroller.pageCache.clear();
                            }
                          },
                          onSpecializationSelected: (specialization) {
                            homecontroller.selectedSpecialization.value =
                                specialization;
                            homecontroller.specializationController.text =
                                specialization.name;
                            homecontroller.pageCache.clear();
                            print(
                              'Selected specialization: ${specialization.name} (ID: ${specialization.id})',
                            );
                          },
                          controller: controller,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Obx(() {
                            if (homecontroller.searchResults.isNotEmpty) {
                              return Column(
                                children: [
                                  SearchResult(
                                    isSaved: widget.isSaved,
                                    onSave: (thesis) {
                                      widget.onSave(thesis);
                                      setState(() {}); // Trigger rebuild
                                    },
                                  ),
                                  resposenavigation(
                                    currentPage:
                                        homecontroller.currentPage.value,
                                    lastPage: homecontroller.lastPage.value,
                                    isSearching:
                                        homecontroller.isSearching.value,
                                    onSearchPrev:
                                        (homecontroller.currentPage.value > 1 &&
                                                !homecontroller
                                                    .isSearching
                                                    .value)
                                            ? () => homecontroller.onSearch(
                                              page:
                                                  homecontroller
                                                      .currentPage
                                                      .value -
                                                  1,
                                            )
                                            : () {},

                                    onSearchNext:
                                        (homecontroller.currentPage.value <
                                                    homecontroller
                                                        .lastPage
                                                        .value &&
                                                !homecontroller
                                                    .isSearching
                                                    .value)
                                            ? () => homecontroller.onSearch(
                                              page:
                                                  homecontroller
                                                      .currentPage
                                                      .value +
                                                  1,
                                            )
                                            : () {},
                                  ),
                                ],
                              );
                            } else {
                              return const SizedBox.shrink();
                            }
                          }),

                          const SizedBox(height: 32),
                          RecentlyAdded(
                            controller: controller,
                            isSaved:
                                (thesis) => controller.savedTheses.any(
                                  (t) => t.id == thesis.id,
                                ),
                            onSave: (thesis) => widget.onSave(thesis),
                          ),
                          const SizedBox(height: 120),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  height: 130,
                  color: const Color(0xFF2563FF),
                  child: Stack(
                    children: [
                      SvgPicture.asset(
                        'assets/Sprinkle (1).svg',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        alignment: Alignment.topCenter,
                      ),
                      Positioned(
                        top: 50,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Text(
                            "المكتبة المركزية",
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
