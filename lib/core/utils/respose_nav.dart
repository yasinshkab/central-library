import 'package:flutter/material.dart';

Widget resposenavigation({
  required int currentPage,
  required int lastPage,
  required bool isSearching,
  required Function() onSearchPrev,
  required Function() onSearchNext,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              currentPage > 1
                  ? const Color(0xFF2563FF)
                  : const Color(0xFFE5EAF2),
          foregroundColor:
              currentPage > 1 ? Colors.white : const Color(0xFFB0B8C1),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        onPressed: onSearchPrev,
        // (page: currentPage - 1)
        child: const Text(
          'السابق',
          style: TextStyle(
            //fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
      const SizedBox(width: 16),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          'صفحة $currentPage من $lastPage',
          style: const TextStyle(
            //fontFamily: 'Cairo',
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
              currentPage < lastPage
                  ? const Color(0xFF2563FF)
                  : const Color(0xFFE5EAF2),
          foregroundColor:
              currentPage < lastPage ? Colors.white : const Color(0xFFB0B8C1),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        onPressed: onSearchNext,
        // (currentPage < lastPage && !isSearching)
        //     ?
        //       onSearchNext
        //       // (page: _currentPage + 1)

        //     : null,
        child: const Text(
          'التالي',
          style: TextStyle(
            //fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    ],
  );
}
