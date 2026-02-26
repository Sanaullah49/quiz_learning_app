import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class OptionTile extends StatelessWidget {
  final String option;
  final bool isSelected;
  final bool isCorrectAnswer;
  final bool isAnswered;
  final bool isTimedOut;
  final VoidCallback? onTap;

  const OptionTile({
    super.key,
    required this.option,
    required this.isSelected,
    required this.isCorrectAnswer,
    required this.isAnswered,
    this.isTimedOut = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = Colors.grey.withValues(alpha: 0.3);
    Color backgroundColor = Colors.white;
    Color textColor = AppColors.textPrimary;
    IconData? trailingIcon;
    Color? iconColor;

    if (isAnswered) {
      if (isCorrectAnswer) {
        borderColor = AppColors.correct;
        backgroundColor = AppColors.correct.withValues(alpha: 0.08);
        textColor = AppColors.correct;
        trailingIcon = Icons.check_circle_rounded;
        iconColor = AppColors.correct;
      } else if (isSelected && !isCorrectAnswer) {
        borderColor = AppColors.incorrect;
        backgroundColor = AppColors.incorrect.withValues(alpha: 0.08);
        textColor = AppColors.incorrect;
        trailingIcon = Icons.cancel_rounded;
        iconColor = AppColors.incorrect;
      }
    } else if (isSelected) {
      borderColor = AppColors.primary;
      backgroundColor = AppColors.primary.withValues(alpha: 0.05);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: borderColor,
              width: isAnswered && (isCorrectAnswer || isSelected) ? 2 : 1.5,
            ),
            boxShadow: [
              if (!isAnswered)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isAnswered && isCorrectAnswer
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, color: iconColor, size: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
