import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class KpiCard extends StatelessWidget {
  final String value;
  final String unit;
  final String label;
  final bool isBad;

  const KpiCard({
    super.key,
    required this.value,
    this.unit = '',
    required this.label,
    this.isBad = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isBad
        ? (isDark ? AppColors.darkRedSoft : AppColors.lightRedSoft)
        : (isDark ? AppColors.darkSurface : AppColors.lightSurface);

    final borderColor = isBad
        ? (isDark ? AppColors.darkRed : AppColors.lightRed)
        : (isDark ? AppColors.darkLine : AppColors.lightLine);

    final textColor = isBad
        ? (isDark ? AppColors.darkRed : AppColors.lightRed)
        : (isDark ? AppColors.darkInk : AppColors.lightInk);

    final labelColor = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
              children: [
                TextSpan(text: value),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: labelColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: labelColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
