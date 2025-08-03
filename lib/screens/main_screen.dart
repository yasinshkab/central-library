import 'package:bookss/screens/ready_paper_page.dart';
import 'package:bookss/widgets/navbar_item.dart';
import 'package:flutter/material.dart';
import 'package:bookss/screens/home_page.dart';
import 'package:bookss/screens/saved_books_page.dart';
import 'package:bookss/screens/reserved_titles_page.dart';
import 'package:get/get.dart';
import 'package:bookss/controllers/thesis_controller.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final ThesisController controller = Get.put(ThesisController());
  int _selectedIndex = 0;
  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomePage(
            onSave: (thesis) {
              final controller = Get.find<ThesisController>();
              if (controller.isThesisSaved(thesis)) {
                controller.removeThesis(thesis);
              } else {
                controller.saveThesis(thesis);
              }
            },
            isSaved:
                (thesis) => Get.find<ThesisController>().isThesisSaved(thesis),
            savedTheses: Get.find<ThesisController>().savedTheses,
            allTheses: controller.theses,
          ),
          SavedBooksPage(),
          ReservedTitlePage(),
          ReadyPaperPage(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 4),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 16,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              buildNavItem(
                icon: Icons.home,
                label: 'الرئيسية',
                onTap: () => _onNavTap(0),
                isActive: _selectedIndex == 0,
              ),
              buildNavItem(
                icon: Icons.bookmark,
                label: 'المحفوظات',
                onTap: () => _onNavTap(1),
                isActive: _selectedIndex == 1,
              ),
              buildNavItem(
                icon: Icons.search,
                label: 'بحث أكاديمي',
                onTap: () => _onNavTap(2),
                isActive: _selectedIndex == 2,
              ),
              buildNavItem(
                icon: Icons.person_search,
                label: 'معاملات جاهزة',
                onTap: () => _onNavTap(3),
                isActive: _selectedIndex == 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
