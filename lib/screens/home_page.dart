import 'package:bookss/controllers/home_controller.dart';
import 'package:bookss/controllers/thesis_controller.dart';
import 'package:bookss/services/thesis_api_service.dart';
import 'package:bookss/sections/recently_added.dart';
import 'package:bookss/widgets/thesis_card.dart';
import 'package:bookss/sections/search_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../models/thesis.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

typedef SaveCallback = void Function(Thesis thesis);
typedef IsSavedCallback = bool Function(Thesis thesis);

class HomePage extends StatefulWidget {
  final SaveCallback onSave;
  final IsSavedCallback isSaved;
  final List<Thesis> savedTheses;
  final List<Thesis> allTheses;
  const HomePage({
    super.key,
    required this.onSave,
    required this.isSaved,
    required this.savedTheses,
    required this.allTheses,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  HomePageController homecontroller = Get.put(HomePageController());
  // Add controllers for university and specialization autocomplete fields
  final TextEditingController universityController = TextEditingController();
  TextEditingController _specializationController = TextEditingController();
  List<Thesis> _searchResults = [];
  int _totalResults = 0;
  int _currentPage = 1;
  int _lastPage = 1;
  final Map<int, List<Thesis>> _pageCache = {};
  final ScrollController _scrollController = ScrollController();
  ThesisController controller = Get.put(ThesisController());
  University? _selectedUniversity;
  Specialization? _selectedSpecialization;
  bool isSearching = false;
  String? _searchWarning;
  String _searchMode = 'title'; // 'title' or 'author'
  String _degreeType = 'Master';
  void onSearch({int page = 1}) async {
    String query = _searchController.text.trim();
    setState(() {
      _searchWarning = null;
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
        _currentPage = page;
        isSearching = false;
      });
      return;
    }
    try {
      isSearching = true;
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
        isSearching = false;
        _currentPage = pagination?['current_page'] ?? 1;
        _lastPage = pagination?['last_page'] ?? 1;
        _totalResults = pagination?['total'] ?? theses.length;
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
      isSearching = false;
      setState(() {
        _searchWarning = 'حدث خطأ أثناء البحث. حاول مرة أخرى.';
        _searchResults = [];
        _totalResults = 0;
        _currentPage = 1;
        _lastPage = 1;
      });
    }
  }

  // late List filtered;
  // void _viewThesis(Thesis thesis) {
  //   // Add navigation to details if needed
  // }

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
      if (_uniFocusNode.hasFocus && universityController.text.isEmpty) {
        universityController.text = ' ';
        Future.delayed(const Duration(milliseconds: 10), () {
          universityController.clear();
        });
      }
    });
  }

  // List<Specialization> get filteredSpecializations {
  //   if (_selectedUniversity == null) return [];
  //   return _selectedUniversity!.specializations;
  // }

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
                        isSearching: isSearching,
                        searchController: _searchController,
                        universityController: universityController,
                        specializationController: _specializationController,
                        degreeType: _degreeType,
                        searchMode: _searchMode,
                        searchWarning: _searchWarning,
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
                          _searchController.clear();
                          universityController.clear();
                          _specializationController.clear();
                          _pageCache.clear();
                          setState(() {
                            _selectedUniversity = null;
                            _selectedSpecialization = null;
                            _degreeType = 'Master';
                            _searchResults = [];
                            _searchWarning = null;
                          });
                        },
                        onUniversitySelected: (university) async {
                          universityController.text = university.name;
                          setState(() {
                            _selectedSpecialization = null;
                            _specializationController.dispose();
                            _specializationController = TextEditingController();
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
                            _specializationController.text =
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
                              'نتائج البحث ($_totalResults):',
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
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        _currentPage > 1
                                            ? const Color(0xFF2563FF)
                                            : const Color(0xFFE5EAF2),
                                    foregroundColor:
                                        _currentPage > 1
                                            ? Colors.white
                                            : const Color(0xFFB0B8C1),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                  ),
                                  onPressed:
                                      (_currentPage > 1 && !isSearching)
                                          ? () {
                                            onSearch(page: _currentPage - 1);
                                          }
                                          : null,
                                  child: const Text(
                                    'السابق',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    'صفحة $_currentPage من $_lastPage',
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Color(0xFF2563FF),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        _currentPage < _lastPage
                                            ? const Color(0xFF2563FF)
                                            : const Color(0xFFE5EAF2),
                                    foregroundColor:
                                        _currentPage < _lastPage
                                            ? Colors.white
                                            : const Color(0xFFB0B8C1),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                  ),
                                  onPressed:
                                      (_currentPage < _lastPage && !isSearching)
                                          ? () {
                                            onSearch(page: _currentPage + 1);
                                          }
                                          : null,
                                  child: const Text(
                                    'التالي',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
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

  @override
  void dispose() {
    _searchController.dispose();
    universityController.dispose();
    _specializationController.dispose();
    super.dispose();
  }
}
