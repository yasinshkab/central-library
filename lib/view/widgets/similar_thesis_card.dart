import 'package:flutter/material.dart';
import 'package:bookss/core/theme/app_theme.dart';

import 'package:bookss/models/thesis.dart';

class SimilarThesisCard extends StatelessWidget {
  final Thesis thesis;
  const SimilarThesisCard({super.key, required this.thesis});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.book, color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    thesis.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person, color: Colors.grey, size: 18),
                const SizedBox(width: 6),
                const Text(
                  'المؤلف: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(thesis.author.name),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.school, color: Colors.grey, size: 18),
                const SizedBox(width: 6),
                const Text(
                  'الجامعة: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: Text(
                    thesis.university.name,

                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
