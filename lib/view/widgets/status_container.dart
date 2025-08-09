import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class StatusContainer extends StatelessWidget {
  final bool isSuccess;
  final String message;

  const StatusContainer({
    super.key,
    required this.isSuccess,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color:
            isSuccess
                ? AppColors.success.withOpacity(0.15)
                : AppColors.warning.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isSuccess
                ? Icons.check_circle_outline
                : Icons.warning_amber_rounded,
            color: isSuccess ? AppColors.success : AppColors.warning,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: isSuccess ? AppColors.success : AppColors.warning,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
