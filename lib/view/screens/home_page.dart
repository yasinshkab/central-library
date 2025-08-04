import 'package:bookss/controllers/home_controller.dart';
import 'package:bookss/controllers/thesis_controller.dart';
import 'package:bookss/core/thesis_api_service.dart';
import 'package:bookss/core/utils/respose_nav.dart';
import 'package:bookss/view/sections/recently_added.dart';
import 'package:bookss/view/widgets/thesis_card.dart';
import 'package:bookss/view/sections/search_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../models/thesis.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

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

  List<Thesis> _searchResults = [];

  final Map<int, List<Thesis>> _pageCache = {};
  final ScrollController _scrollController = ScrollController();
  ThesisController controller = Get.find();
  // ThesisController()
  University? _selectedUniversity;
  Specialization? _selectedSpecialization;
  String _searchMode = 'title'; // 'title' or 'author'
  String _degreeType = 'Master';
  void onSearch({int page = 1}) async {
    String query = homecontroller.searchController.text.trim();
    setState(() {
      homecontroller.searchWarning = null;
    });
    // Scroll to top when changing page
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
    // If title is empty, only search if both university and specialization are selected
    bool canSearchByUniSpec =
        query.isEmpty &&
        _selectedUniversity != null &&
        _selectedSpecialization != null;
    bool canSearchNormal = query.isNotEmpty;
    if (!(canSearchNormal || canSearchByUniSpec)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          behavior: SnackBarBehavior.floating,
          content: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 30 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: AwesomeSnackbarContent(
              title: 'تحذير',
              message: 'يرجى إدخال عنوان أو اختيار جامعة وتخصص للبحث.',
              contentType: ContentType.warning,
            ),
          ),
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }
    // Check cache first
    if (_pageCache.containsKey(page)) {
      setState(() {
        _searchResults = _pageCache[page]!;
        homecontroller.currentPage = page;
        homecontroller.isSearching.value = false;
      });
      return;
    }
    try {
      homecontroller.isSearching.value = true;
      final api = ThesisApiService();
      int degreeId =
          _degreeType == 'Phd' ? 1 : (_degreeType == 'Master' ? 3 : 0);
      // If searching by university and specialization only, pass empty string for query and correct params
      final result = await api.mainsearch(
        canSearchByUniSpec ? '' : query,
        _searchMode,
        _selectedUniversity?.id,
        _selectedSpecialization?.id,
        degreeId,
        page: page,
      );
      final theses = result['theses'] as List<Thesis>;
      final pagination = result['pagination'] as Map<String, dynamic>?;
      setState(() {
        _searchResults = theses;
        homecontroller.isSearching.value = false;
        homecontroller.currentPage = pagination?['current_page'] ?? 1;
        homecontroller.lastPage = pagination?['last_page'] ?? 1;
        homecontroller.totalResults = pagination?['total'] ?? theses.length;
        _pageCache[page] = theses;
      });
      if (mounted && theses.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            behavior: SnackBarBehavior.floating,
            content: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: AwesomeSnackbarContent(
                title: 'تم البحث',
                message: 'لم يتم العثور على نتائج.',
                contentType: ContentType.failure,
              ),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      homecontroller.isSearching.value = false;
      setState(() {
        homecontroller.searchWarning = 'حدث خطأ أثناء البحث. حاول مرة أخرى.';
        _searchResults = [];
        homecontroller.totalResults = 0;
        homecontroller.currentPage = 1;
        homecontroller.lastPage = 1;
      });
    }
  }

  final FocusNode _uniFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Fetch universities with specializations on start
    controller.fetchUniversitiesWithSpecializationsAndSet();
    controller.fetchThesesOnDemand();
    // Load saved theses from storage (ensure this is implemented in your controller)
    controller.loadSavedTheses().then((_) {
      setState(() {}); // Rebuild to update saved icon state
    });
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
                    // Background image
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 140,
                        right: 12,
                        left: 12,
                      ),
                      child: SearchSection(
                        isSearching: homecontroller.isSearching.value,
                        searchController: homecontroller.searchController,
                        universityController:
                            homecontroller.universityController,
                        specializationController:
                            homecontroller.specializationController,
                        degreeType: _degreeType,
                        searchMode: _searchMode,
                        searchWarning: homecontroller.searchWarning,
                        searchResults: _searchResults,
                        onSearchModeChanged: (mode) {
                          setState(() {
                            _searchMode = mode;
                          });
                        },
                        onDegreeTypeChanged: (type) {
                          setState(() {
                            _degreeType = type;
                          });
                        },
                        onSearch: () {
                          // if (_searchController.text.isNotEmpty) {
                          onSearch();
                          // } else {
                          //   ScaffoldMessenger.of(context).showSnackBar(
                          //     SnackBar(
                          //       elevation: 0,
                          //       backgroundColor: Colors.transparent,
                          //       behavior: SnackBarBehavior.floating,
                          //       content: TweenAnimationBuilder<double>(
                          //         tween: Tween<double>(begin: 0.0, end: 1.0),
                          //         duration: const Duration(milliseconds: 600),
                          //         curve: Curves.easeOutCubic,
                          //         builder: (context, value, child) {
                          //           return Opacity(
                          //             opacity: value,
                          //             child: Transform.translate(
                          //               offset: Offset(0, 30 * (1 - value)),
                          //               child: child,
                          //             ),
                          //           );
                          //         },
                          //         child: AwesomeSnackbarContent(
                          //           title: 'تحذير',
                          //           message: 'يرجى إدخال نص للبحث.',
                          //           contentType: ContentType.warning,
                          //         ),
                          //       ),
                          //       duration: const Duration(seconds: 5),
                          //     ),
                          //   );
                          //   return;
                          // }
                        },
                        onClearFilters: () {
                          homecontroller.searchController.clear();
                          homecontroller.universityController.clear();
                          homecontroller.specializationController.clear();
                          _pageCache.clear();
                          setState(() {
                            _selectedUniversity = null;
                            _selectedSpecialization = null;
                            _degreeType = 'Master';
                            _searchResults = [];
                            homecontroller.searchWarning = null;
                          });
                        },
                        onUniversitySelected: (university) async {
                          homecontroller.universityController.text =
                              university.name;
                          setState(() {
                            _selectedSpecialization = null;
                            homecontroller.specializationController.dispose();
                            homecontroller.specializationController =
                                TextEditingController();
                            _selectedUniversity = university;
                            _pageCache
                                .clear(); // Clear cache when university changes
                          });
                          if (university.specializations.isEmpty) {
                            final fetchedUni = await controller
                                .fetchUniversityById(university.id);
                            setState(() {
                              _selectedUniversity = fetchedUni;
                              _pageCache
                                  .clear(); // Clear cache when university changes
                            });
                          }
                        },
                        onSpecializationSelected: (specialization) {
                          setState(() {
                            _selectedSpecialization = specialization;
                            homecontroller.specializationController.text =
                                specialization.name;
                            _pageCache
                                .clear(); // Clear cache when specialization changes
                          });
                        },
                        controller: controller,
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
                          if (_searchResults.isNotEmpty) ...[
                            Text(
                              'نتائج البحث (${homecontroller.totalResults}):',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _searchResults.length,
                              itemBuilder: (context, index) {
                                final thesis = _searchResults[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: ThesisCard(
                                    thesis: thesis,
                                    isSaved: controller.savedTheses.any(
                                      (t) => t.id == thesis.id,
                                    ),
                                    onSave: () => widget.onSave(thesis),
                                  ),
                                );
                              },
                            ),
                            resposenavigation(
                              currentPage: homecontroller.currentPage,
                              lastPage: homecontroller.lastPage,
                              isSearching: homecontroller.isSearching.value,
                              onSearchPrev:
                                  (homecontroller.currentPage > 1 &&
                                          !homecontroller.isSearching.value)
                                      ? () {
                                        onSearch(
                                          page: homecontroller.currentPage - 1,
                                        );
                                      }
                                      : () {},
                              onSearchNext:
                                  (homecontroller.currentPage <
                                              homecontroller.lastPage &&
                                          !homecontroller.isSearching.value)
                                      ? () {
                                        onSearch(
                                          page: homecontroller.currentPage + 1,
                                        );
                                      }
                                      : () {},
                            ),
                          ],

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
                              fontFamily: 'Cairo',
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

  // Helper function to normalize Arabic text (removes diacritics and unifies forms)

  // @override
  // void dispose() {
  //   homecontroller.searchController.dispose();
  //   homecontroller.universityController.dispose();
  //   _specializationController.dispose();
  //   super.dispose();
  // }
}
