import 'package:flutter/material.dart';
import '../dialogs/pm_done_sheet.dart';
import '../dialogs/pm_form_sheet.dart';
import '../models/derived_stats.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/status_pill.dart';

class PlanScreen extends StatelessWidget {
  final AppState state;

  const PlanScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final d = state.derive();

    if (state.pmTasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.event_note_outlined, size: 54, color: AppColors.lightMuted),
              const SizedBox(height: 16),
              const Text(
                'No preventive maintenance plan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add routine checks for each machine: what to do, how often, and when it was last done. Torque alerts you when each is due.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => PmFormSheet.show(context, state),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add task'),
              ),
            ],
          ),
        ),
      );
    }

    // Machine filter dropdown
    final machineOptions = [
      const DropdownMenuItem(value: '', child: Text('All machines')),
      ...state.machines.map((m) => DropdownMenuItem(value: m.id, child: Text('${m.code}  ${m.name}'))),
    ];

    final groups = [
      {'title': 'Overdue', 'key': 'overdue', 'color': PillColor.red},
      {'title': 'Due this week', 'key': 'soon', 'color': PillColor.amber},
      {'title': 'On track', 'key': 'ok', 'color': PillColor.green},
      {'title': 'Needs a last done date', 'key': 'none', 'color': PillColor.grey},
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // Filter by machine
        Container(
          constraints: const BoxConstraints(maxWidth: 320),
          child: DropdownButtonFormField<String>(
            value: state.planMachineId,
            decoration: const InputDecoration(labelText: 'Show tasks for'),
            items: machineOptions,
            onChanged: (val) => state.setPlanMachineId(val ?? ''),
          ),
        ),
        const SizedBox(height: 20),

        ...groups.map((g) {
          final gKey = g['key'] as String;
          final gTitle = g['title'] as String;
          final pColor = g['color'] as PillColor;

          final items = d.pmsWithInfo.where((p) {
            final matchesMachine = state.planMachineId.isEmpty || p.task.machine == state.planMachineId;
            return p.info.status == gKey && matchesMachine;
          }).toList();

          if (items.isEmpty) return const SizedBox();

          items.sort((a, b) => (a.info.daysLeft ?? 9999).compareTo(b.info.daysLeft ?? 9999));

          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      gTitle.toUpperCase(),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                    ),
                    Text(
                      items.length.toString(),
                      style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: items.map((p) => _buildPmTaskRow(context, p, d, pColor)).toList(),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPmTaskRow(BuildContext context, PmTaskWithInfo p, DerivedData d, PillColor pColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final m = d.machineById[p.task.machine];

    Color stripeColor;
    switch (pColor) {
      case PillColor.red:
        stripeColor = isDark ? AppColors.darkRed : AppColors.lightRed;
        break;
      case PillColor.amber:
        stripeColor = isDark ? AppColors.darkAmber : AppColors.lightAmber;
        break;
      case PillColor.green:
        stripeColor = isDark ? AppColors.darkGreen : AppColors.lightGreen;
        break;
      case PillColor.grey:
      default:
        stripeColor = isDark ? AppColors.darkLine2 : AppColors.lightLine2;
        break;
    }

    return InkWell(
      onTap: () => PmFormSheet.show(context, state, task: p.task),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: stripeColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.task.task,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${m != null ? m.name : "Unknown machine"} · ${p.task.freq}'
                            '${p.task.last.isNotEmpty ? " · last done ${state.formatDateDisplay(p.task.last)}" : ""}'
                            '${p.task.tech.isNotEmpty ? " · ${p.task.tech}" : ""}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusPill(text: p.info.displayText, color: pColor),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => PmDoneSheet.show(context, state, p.task),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Done', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
