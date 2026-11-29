import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum MeterStatus { ok, warn, bad }

class MeterBar extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final MeterStatus status;
  final double height;

  const MeterBar({
    super.key,
    required this.progress,
    this.status = MeterStatus.ok,
    this.height = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color fillColor;
    switch (status) {
      case MeterStatus.bad:
        fillColor = isDark ? AppColors.darkRed : AppColors.lightRed;
        break;
      case MeterStatus.warn:
        fillColor = isDark ? AppColors.darkAmber : AppColors.lightAmber;
        break;
      case MeterStatus.ok:
      default:
        fillColor = isDark ? AppColors.darkGreen : AppColors.lightGreen;
        break;
    }

    final trackColor = isDark ? AppColors.darkLine2 : AppColors.lightLine2;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
      ),
    );
  }
}
