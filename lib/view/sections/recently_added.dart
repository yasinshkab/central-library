import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/thesis_controller.dart';
import '../widgets/thesis_card.dart';
import '../../models/thesis.dart';

typedef SaveCallback = void Function(Thesis thesis);
typedef IsSavedCallback = bool Function(Thesis thesis);

class RecentlyAdded extends StatelessWidget {
  final ThesisController controller;
  final IsSavedCallback isSaved;
  final SaveCallback onSave;

  const RecentlyAdded({
    super.key,
    required this.controller,
    required this.isSaved,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.theses.isEmpty) return const SizedBox.shrink();
      final latest =
          controller.theses.length > 4
              ? controller.theses.take(4).toList()
              : controller.theses;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'أضيفت مؤخراً',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  latest
                      .map(
                        (thesis) => Padding(
                          padding: const EdgeInsets.only(left: 12.0),
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width - 40,
                            child: ThesisCard(
                              onTap: () => controller.openPdf(context, thesis),
                              thesis: thesis,
                              isSaved: isSaved(thesis),
                              onSave: () => onSave(thesis),
                            ),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
        ],
      );
    });
  }
}
