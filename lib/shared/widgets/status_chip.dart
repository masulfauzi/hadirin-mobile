import 'package:flutter/material.dart';
import 'package:hadirin_mobile/core/theme/app_theme.dart';

enum StatusChipVariant { success, error, warning, info, neutral }

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.variant});

  final String label;
  final StatusChipVariant variant;

  ({Color bg, Color fg}) get _colors {
    switch (variant) {
      case StatusChipVariant.success:
        return (bg: AppColors.successBg, fg: const Color(0xFF047857));
      case StatusChipVariant.error:
        return (bg: AppColors.errorBg, fg: AppColors.error);
      case StatusChipVariant.warning:
        return (bg: AppColors.warningBg, fg: const Color(0xFFB45309));
      case StatusChipVariant.info:
        return (bg: AppColors.infoBg, fg: AppColors.primaryDark);
      case StatusChipVariant.neutral:
        return (bg: AppColors.neutralBg, fg: AppColors.slate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelMd.copyWith(
          color: colors.fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
