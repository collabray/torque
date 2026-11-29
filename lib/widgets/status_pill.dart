import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum PillColor { red, amber, green, blue, grey }

class StatusPill extends StatelessWidget {
  final String text;
  final PillColor color;
  final bool isSmall;

  const StatusPill({
    super.key,
    required this.text,
    required this.color,
    this.isSmall = false,
  });

  factory StatusPill.fromStatus(String status) {
    switch (status) {
      case 'Completed':
        return StatusPill(text: status, color: PillColor.green);
      case 'In process':
        return StatusPill(text: status, color: PillColor.amber);
      case 'Scheduled':
        return StatusPill(text: status, color: PillColor.blue);
      case 'On hold':
      case 'Pending':
      default:
        return StatusPill(text: status, color: PillColor.grey);
    }
  }

  factory StatusPill.fromPriority(String priority) {
    switch (priority) {
      case 'Urgent':
        return StatusPill(text: priority, color: PillColor.red);
      case 'High':
        return StatusPill(text: priority, color: PillColor.amber);
      case 'Regular':
        return StatusPill(text: priority, color: PillColor.blue);
      case 'Low':
      default:
        return StatusPill(text: priority, color: PillColor.grey);
    }
  }

  factory StatusPill.fromCriticality(String crit) {
    switch (crit) {
      case 'A':
        return StatusPill(text: 'Class A', color: PillColor.red);
      case 'B':
        return StatusPill(text: 'Class B', color: PillColor.amber);
      case 'C':
      default:
        return StatusPill(text: 'Class C', color: PillColor.grey);
    }
  }

  factory StatusPill.fromMachineStatus(String status) {
    switch (status) {
      case 'Under repair':
        return StatusPill(text: status, color: PillColor.red);
      case 'Running':
        return StatusPill(text: status, color: PillColor.green);
      case 'Standby':
      case 'Retired':
      default:
        return StatusPill(text: status, color: PillColor.grey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg;
    Color fg;

    switch (color) {
      case PillColor.red:
        bg = isDark ? AppColors.darkRedSoft : AppColors.lightRedSoft;
        fg = isDark ? AppColors.darkRed : AppColors.lightRed;
        break;
      case PillColor.amber:
        bg = isDark ? AppColors.darkAmberSoft : AppColors.lightAmberSoft;
        fg = isDark ? AppColors.darkAmber : AppColors.lightAmber;
        break;
      case PillColor.green:
        bg = isDark ? AppColors.darkGreenSoft : AppColors.lightGreenSoft;
        fg = isDark ? AppColors.darkGreen : AppColors.lightGreen;
        break;
      case PillColor.blue:
        bg = isDark ? AppColors.darkBlueSoft : AppColors.lightBlueSoft;
        fg = isDark ? AppColors.darkBlue : AppColors.lightBlue;
        break;
      case PillColor.grey:
        bg = isDark ? AppColors.darkGreySoft : AppColors.lightGreySoft;
        fg = isDark ? AppColors.darkGrey : AppColors.lightGrey;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 6 : 8,
        vertical: isSmall ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: isSmall ? 11 : 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
