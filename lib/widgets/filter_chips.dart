import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FilterChipOption {
  final String key;
  final String label;
  final int? count;

  const FilterChipOption({
    required this.key,
    required this.label,
    this.count,
  });
}

class TorqueFilterChips extends StatelessWidget {
  final List<FilterChipOption> options;
  final String selectedKey;
  final ValueChanged<String> onSelected;

  const TorqueFilterChips({
    super.key,
    required this.options,
    required this.selectedKey,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((opt) {
          final isSelected = opt.key == selectedKey;
          final title = opt.count != null ? '${opt.label} · ${opt.count}' : opt.label;

          final bg = isSelected
              ? (isDark ? AppColors.darkSurface : AppColors.lightSurface)
              : Colors.transparent;

          final border = isSelected
              ? (isDark ? AppColors.darkAccent : AppColors.lightAccent)
              : (isDark ? AppColors.darkLine2 : AppColors.lightLine);

          final fg = isSelected
              ? (isDark ? AppColors.darkInk : AppColors.lightInk)
              : (isDark ? AppColors.darkMuted : AppColors.lightMuted);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => onSelected(opt.key),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: border, width: isSelected ? 1.5 : 1.0),
                ),
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
