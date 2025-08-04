import 'package:bookss/controllers/reserved_titles.dart';
import 'package:flutter/material.dart';

Widget themassagecard({required ReservedTitlesController controller}) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
    decoration: BoxDecoration(
      color:
          controller.foundThesis.value == null
              ? const Color(0xFF43A047).withOpacity(
                0.15,
              ) // less saturated green
              : const Color(
                0xFFFFA000,
              ).withOpacity(0.15), // less saturated amber/brown
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(
          controller.foundThesis.value == null
              ? Icons.check_circle_outline
              : Icons.warning_amber_rounded,
          color:
              controller.foundThesis.value == null
                  ? const Color(0xFF43A047) // dark green
                  : const Color(0xFFFFA000), // dark amber
          size: 24,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            controller.foundThesis.value == null
                ? 'العنوان غير محجوز ويمكنك استخدامه.'
                : 'العنوان محجوز بالفعل وتم العثور على رسالة بحثية مطابقة.',
            style: TextStyle(
              color:
                  controller.foundThesis.value == null
                      ? const Color(0xFF388E3C) // text green
                      : const Color(0xFF6D4C1B), // text amber/brown
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );
}
