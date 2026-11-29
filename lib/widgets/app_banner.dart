import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SampleDataBanner extends StatelessWidget {
  final VoidCallback onClear;

  const SampleDataBanner({
    super.key,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? AppColors.darkBlueSoft : AppColors.lightBlueSoft;
    final fg = isDark ? AppColors.darkBlue : AppColors.lightBlue;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Looking at sample data from a printing plant.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onClear,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: fg,
            ),
            child: const Text(
              'Clear sample',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
