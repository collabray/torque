import 'package:flutter/material.dart';
import '../dialogs/machine_form_sheet.dart';
import '../models/derived_stats.dart';
import '../models/machine.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/filter_chips.dart';
import '../widgets/meter_bar.dart';
import '../widgets/status_pill.dart';

class MachinesScreen extends StatelessWidget {
  final AppState state;

  const MachinesScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final d = state.derive();

    if (state.machines.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.precision_manufacturing_outlined, size: 54, color: AppColors.lightMuted),
              const SizedBox(height: 16),
              const Text(
                'No machines registered',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Register the machines in your plant to start tracking availability, breakdowns, PM schedules and costs.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => MachineFormSheet.show(context, state),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Register first machine'),
              ),
            ],
          ),
        ),
      );
    }

    final allCount = state.machines.length;
    final classACount = state.machines.where((m) => m.crit == 'A').length;
    final repairCount = state.machines.where((m) => m.status == 'Under repair').length;
    final attnCount = state.machines.where((m) => state.reminders(m, d).any((r) => r.severity >= 2.0)).length;

    final filterOptions = [
      FilterChipOption(key: 'all', label: 'All', count: allCount),
      FilterChipOption(key: 'A', label: 'Class A', count: classACount),
      FilterChipOption(key: 'attn', label: 'Needs attention', count: attnCount),
      FilterChipOption(key: 'repair', label: 'Under repair', count: repairCount),
    ];

    // Filter machines
    final q = state.machineQuery.trim().toLowerCase();
    final filtered = state.machines.where((m) {
      if (state.machineFilter == 'A' && m.crit != 'A') return false;
      if (state.machineFilter == 'repair' && m.status != 'Under repair') return false;
      if (state.machineFilter == 'attn') {
        final rem = state.reminders(m, d);
        if (!rem.any((r) => r.severity >= 2.0)) return false;
      }

      if (q.isEmpty) return true;
      final searchable = '${m.name} ${m.code} ${m.make} ${m.model} ${m.serial} ${m.location} ${m.category}'.toLowerCase();
      return searchable.contains(q);
    }).toList();

    filtered.sort((a, b) => a.code.compareTo(b.code));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              TorqueFilterChips(
                options: filterOptions,
                selectedKey: state.machineFilter,
                onSelected: (key) => state.setMachineFilter(key),
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (val) => state.setMachineQuery(val),
                decoration: InputDecoration(
                  hintText: 'Search by name, ID, make, serial or location',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: state.machineQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => state.setMachineQuery(''),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No matching machines. Try another filter or search.'))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filtered.length,
                  separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) {
                    return _buildMachineCard(context, filtered[i], d);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMachineCard(BuildContext context, Machine m, DerivedData d) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final st = d.statsByMachineId[m.id];
    final docsCount = m.documentsCount;
    final avail = st?.avail != null ? '${(st!.avail! * 100).toStringAsFixed(1)}%' : '–';

    final nextPm = d.pmsWithInfo
        .where((p) => p.task.machine == m.id && p.info.nextDate != null)
        .toList()
      ..sort((a, b) => (a.info.daysLeft ?? 999).compareTo(b.info.daysLeft ?? 999));

    final nextPmText = (st != null && st.pmOver > 0)
        ? '${st.pmOver} ${st.pmOver == 1 ? "PM task" : "PM tasks"} overdue'
        : (nextPm.isNotEmpty
            ? (nextPm.first.info.daysLeft! < 0
                ? 'Next PM: overdue'
                : (nextPm.first.info.daysLeft == 0
                    ? 'Next PM: today'
                    : 'Next PM: in ${nextPm.first.info.daysLeft} ${nextPm.first.info.daysLeft == 1 ? "day" : "days"}'))
            : 'No PM planned');

    final meterStatus = docsCount < 2
        ? MeterStatus.bad
        : (docsCount < 4 ? MeterStatus.warn : MeterStatus.ok);

    return Card(
      child: InkWell(
        onTap: () => state.navigateTo('machine', machineId: m.id),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top line: Name + pills
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${m.code} · ${m.category.isNotEmpty ? m.category : "No category"}'
                          '${m.location.isNotEmpty ? " · ${m.location}" : ""}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      StatusPill.fromCriticality(m.crit),
                      StatusPill.fromMachineStatus(m.status),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Metrics dl: Availability, Breakdowns, Downtime
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Availability',
                          style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          avail,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Breakdowns',
                          style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          st?.br.toString() ?? '0',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Downtime',
                          style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${(st?.down ?? 0.0).toStringAsFixed(1)} h',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Meter
              MeterBar(
                progress: docsCount / 4.0,
                status: meterStatus,
              ),
              const SizedBox(height: 8),

              // Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Documents $docsCount of 4',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
                  ),
                  Text(
                    nextPmText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: (st != null && st.pmOver > 0) ? FontWeight.w600 : FontWeight.w500,
                      color: (st != null && st.pmOver > 0)
                          ? (isDark ? AppColors.darkRed : AppColors.lightRed)
                          : (isDark ? AppColors.darkMuted : AppColors.lightMuted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
