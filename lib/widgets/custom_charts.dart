import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HorizontalBarItem {
  final String label;
  final double value;
  final String displayValue;

  const HorizontalBarItem({
    required this.label,
    required this.value,
    required this.displayValue,
  });
}

class HorizontalBarChart extends StatelessWidget {
  final String title;
  final List<HorizontalBarItem> items;
  final String emptyMessage;

  const HorizontalBarChart({
    super.key,
    required this.title,
    required this.items,
    this.emptyMessage = 'No data recorded in this period.',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkLine : AppColors.lightLine;
    final titleColor = isDark ? AppColors.darkInk : AppColors.lightInk;
    final textColor = isDark ? AppColors.darkInk : AppColors.lightInk;
    final mutedColor = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final barColor = isDark ? AppColors.darkAccent : AppColors.lightAccent;

    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              emptyMessage,
              style: TextStyle(fontSize: 13, color: mutedColor),
            ),
          ],
        ),
      );
    }

    final maxValue = items.map((e) => e.value).fold<double>(0.0, max);
    final effectiveMax = maxValue > 0 ? maxValue : 1.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 14),
          ...items.map((item) {
            final share = (item.value / effectiveMax).clamp(0.02, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          children: [
                            Container(
                              height: 16,
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            Container(
                              height: 16,
                              width: constraints.maxWidth * share,
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 55,
                    child: Text(
                      item.displayValue,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class VerticalBarItem {
  final String label;
  final int value;

  const VerticalBarItem({
    required this.label,
    required this.value,
  });
}

class VerticalBarChart extends StatelessWidget {
  final String title;
  final List<VerticalBarItem> items;

  const VerticalBarChart({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkLine : AppColors.lightLine;
    final titleColor = isDark ? AppColors.darkInk : AppColors.lightInk;
    final textColor = isDark ? AppColors.darkInk : AppColors.lightInk;
    final mutedColor = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final barColor = isDark ? AppColors.darkAccent : AppColors.lightAccent;

    final maxValue = items.map((e) => e.value).fold<int>(0, max);
    final effectiveMax = maxValue > 0 ? maxValue.toDouble() : 1.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: items.map((item) {
                final ratio = item.value / effectiveMax;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        item.value.toString(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: ratio.clamp(0.04, 1.0),
                            widthFactor: 0.55,
                            child: Container(
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        height: 1,
                        color: isDark ? AppColors.darkLine2 : AppColors.lightLine2,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11,
                          color: mutedColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
