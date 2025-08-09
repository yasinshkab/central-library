import 'package:bookss/controllers/home_controller.dart';
import 'package:bookss/controllers/thesis_controller.dart';
import 'package:bookss/models/thesis.dart';
import 'package:bookss/view/widgets/thesis_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

typedef SaveCallback = void Function(Thesis thesis);
typedef IsSavedCallback = bool Function(Thesis thesis);

class SearchResult extends StatefulWidget {
  final IsSavedCallback isSaved;
  final SaveCallback onSave;
  const SearchResult({
    super.key,
    required this.isSaved,
    required this.onSave,
  });

  @override
  State<SearchResult> createState() => _SearchResultState();
}

class _SearchResultState extends State<SearchResult> {
  HomePageController homecontroller = Get.find<HomePageController>();
  ThesisController controller = Get.find<ThesisController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'نتائج البحث (${homecontroller.totalResults.value}):',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: homecontroller.searchResults.length,
          itemBuilder: (context, index) {
            final thesis = homecontroller.searchResults[index];
            return Padding(
              key: ValueKey(thesis.id),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: ThesisCard(
                onTap: () => controller.openPdf(context, thesis),
                thesis: thesis,
                isSaved: widget.isSaved(thesis),
                onSave: () => widget.onSave(thesis),
              ),
            );
          },
        ),
      ],
    );
  }
}