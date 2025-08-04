import 'package:flutter/material.dart';
import 'package:bookss/core/theme/app_theme.dart';

Widget buildNavItem({
  required void Function() onTap,
  required IconData icon,
  required String label,
  required bool isActive,
}) {
  return GestureDetector(
    onTap: onTap,

    child: AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color:
            isActive
                ? AppColors.primaryLight
                : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? AppColors.primary : Colors.black38,
            size: 24,
          ),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: TextStyle(
              color: isActive ? AppColors.primary : Colors.black38,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              fontSize: 11,
            ),
            child: Text(label, style: const TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    ),
  );
}
