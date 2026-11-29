import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../dialogs/job_form_sheet.dart';
import '../dialogs/machine_form_sheet.dart';
import '../dialogs/part_form_sheet.dart';
import '../dialogs/pm_form_sheet.dart';
import '../models/derived_stats.dart';
import '../models/job.dart';
import '../models/part.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_banner.dart';
import '../widgets/custom_charts.dart';
import '../widgets/kpi_card.dart';
import '../widgets/status_pill.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;

  const HomeScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final d = state.derive();
    final att = state.attention(d);

    // If completely empty
    if (state.machines.isEmpty && state.jobs.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.precision_manufacturing_outlined, size: 64, color: AppColors.lightAccent),
              const SizedBox(height: 16),
              const Text(
                'Start with your machines',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Register the machines in your plant first. Then record jobs, set up preventive maintenance, and this page fills with what needs attention.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => MachineFormSheet.show(context, state),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Register first machine'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => state.loadSampleData(),
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Load sample data'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    // Top status line
    List<Widget> statusBadges = [];
    if (att.isEmpty) {
      statusBadges.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.lightGreen, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            const Text('Nothing urgent. The plant is on track.', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      );
    } else {
      if (d.overdueJobs.isNotEmpty) {
        statusBadges.add(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.lightRed, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text('${d.overdueJobs.length} ${d.overdueJobs.length == 1 ? "job" : "jobs"} overdue',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.lightRed)),
            ],
          ),
        );
      }
      if (d.overduePms.isNotEmpty) {
        statusBadges.add(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.lightRed, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text('${d.overduePms.length} ${d.overduePms.length == 1 ? "PM task" : "PM tasks"} overdue',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.lightRed)),
            ],
          ),
        );
      }
      if (d.urgentOpenJobs.isNotEmpty) {
        statusBadges.add(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.lightAmber, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text('${d.urgentOpenJobs.length} urgent open',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.lightAmber)),
            ],
          ),
        );
      }
      if (d.partsToReorder.isNotEmpty) {
        statusBadges.add(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.lightAmber, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text('${d.partsToReorder.length} ${d.partsToReorder.length == 1 ? "part" : "parts"} to reorder',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.lightAmber)),
            ],
          ),
        );
      }
    }

    // Chart 1: Downtime by machine (top 6)
    final downItems = state.machines
        .map((m) => HorizontalBarItem(
              label: m.name,
              value: d.statsByMachineId[m.id]?.down ?? 0.0,
              displayValue: '${(d.statsByMachineId[m.id]?.down ?? 0.0).toStringAsFixed(1)} h',
            ))
        .where((x) => x.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topDown = downItems.take(6).toList();

    // Chart 2: Jobs per month (last 6 months)
    final months = <VerticalBarItem>[];
    final now = DateTime.now();
    for (int i = 5; i >= 0; i--) {
      final monthStart = DateTime(now.year, now.month - i, 1);
      final monthEnd = DateTime(now.year, now.month - i + 1, 1);
      final startIso = DateFormat('yyyy-MM-dd').format(monthStart);
      final endIso = DateFormat('yyyy-MM-dd').format(monthEnd);
      final count = state.jobs.where((j) => j.date.compareTo(startIso) >= 0 && j.date.compareTo(endIso) < 0).length;
      months.add(VerticalBarItem(
        label: DateFormat('MMM').format(monthStart),
        value: count,
      ));
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        if (state.hasSampleData)
          SampleDataBanner(onClear: () => state.clearSampleData()),

        // Status pill row
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: statusBadges,
        ),
        const SizedBox(height: 16),

        // Quick action buttons
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              onPressed: () => JobFormSheet.show(context, state),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New job'),
            ),
            OutlinedButton.icon(
              onPressed: () => JobFormSheet.show(
                context,
                state,
                presetType: 'Repair',
                presetPriority: 'High',
                presetStatus: 'In process',
              ),
              icon: const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.lightRed),
              label: const Text('Log breakdown'),
            ),
            OutlinedButton.icon(
              onPressed: () => state.navigateTo('plan'),
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text('Mark PM done'),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Section: Needs Attention
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'NEEDS ATTENTION',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5),
            ),
            Text(
              '${att.length} ${att.length == 1 ? "item" : "items"}, urgent first',
              style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (att.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isDark ? AppColors.darkLine : AppColors.lightLine),
            ),
            child: const Text('All clear: No overdue or urgent work, no PM tasks due soon, and no parts at minimum stock.'),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: att.take(8).map((a) => _buildAttentionRow(context, a, d)).toList(),
            ),
          ),
        const SizedBox(height: 24),

        // Section: KPIs
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'LAST ${d.periodDays} DAYS',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5),
            ),
            Text(
              'Scheduled ${d.scheduledHoursPerMachine.round()} h / machine',
              style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
            ),
          ],
        ),
        const SizedBox(height: 8),

        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 600;
            return GridView.count(
              crossAxisCount: isWide ? 3 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: isWide ? 2.2 : 1.7,
              children: [
                KpiCard(value: d.openJobs.length.toString(), label: 'Open jobs'),
                KpiCard(
                  value: d.overdueJobs.length.toString(),
                  label: 'Overdue jobs',
                  isBad: d.overdueJobs.isNotEmpty,
                ),
                KpiCard(
                  value: d.totalDowntime.toStringAsFixed(1),
                  unit: 'h',
                  label: 'Downtime',
                ),
                KpiCard(
                  value: d.plantAvailability != null ? (d.plantAvailability! * 100).toStringAsFixed(1) : '–',
                  unit: d.plantAvailability != null ? '%' : '',
                  label: 'Plant availability',
                ),
                KpiCard(
                  value: d.plantMttr != null ? d.plantMttr!.toStringAsFixed(1) : '–',
                  unit: d.plantMttr != null ? 'h' : '',
                  label: 'Average repair time (MTTR)',
                ),
                KpiCard(
                  value: d.plantMtbf != null ? d.plantMtbf!.round().toString() : 'None',
                  unit: d.plantMtbf != null ? 'h' : '',
                  label: 'Time between failures (MTBF)',
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),

        // Section: Where the time goes
        const Text(
          'WHERE THE TIME GOES',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
        const SizedBox(height: 8),

        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;
            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: HorizontalBarChart(
                      title: 'Downtime by machine, hours',
                      items: topDown,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: VerticalBarChart(
                      title: 'Jobs raised per month',
                      items: months,
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: [
                HorizontalBarChart(
                  title: 'Downtime by machine, hours',
                  items: topDown,
                ),
                const SizedBox(height: 12),
                VerticalBarChart(
                  title: 'Jobs raised per month',
                  items: months,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildAttentionRow(BuildContext context, AttentionItem a, DerivedData d) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (a.kind == 'text') {
      return ListTile(
        leading: const Icon(Icons.warning_amber_rounded, color: AppColors.lightAmber),
        title: Text(a.text, style: const TextStyle(fontSize: 14)),
      );
    }

    if (a.kind == 'job') {
      final j = a.target as Job;
      final f = state.jobFlag(j);
      final m = d.machineById[j.machine];
      final isOverdue = f == 'overdue';

      return ListTile(
        onTap: () => JobFormSheet.show(context, state, job: j),
        leading: Icon(
          Icons.build_outlined,
          color: isOverdue ? AppColors.lightRed : AppColors.lightAmber,
        ),
        title: Text(
          j.desc,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          '${isOverdue ? "Job overdue" : "Urgent job"} · ${m != null ? m.name : "Machine"}'
          '${(m != null && m.crit == "A") ? " · Class A" : ""} · ${j.workOrderNo}',
          style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
        ),
        trailing: StatusPill.fromStatus(j.status),
      );
    }

    if (a.kind == 'pm') {
      final p = a.target as PmTaskWithInfo;
      final m = d.machineById[p.task.machine];
      final isOverdue = p.info.status == 'overdue';

      return ListTile(
        onTap: () => PmFormSheet.show(context, state, task: p.task),
        leading: Icon(
          Icons.calendar_today_outlined,
          color: isOverdue ? AppColors.lightRed : AppColors.lightAmber,
        ),
        title: Text(
          p.task.task,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          'PM task · ${m != null ? m.name : "Machine"}',
          style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
        ),
        trailing: StatusPill(
          text: p.info.displayText,
          color: isOverdue ? PillColor.red : PillColor.amber,
        ),
      );
    }

    if (a.kind == 'part') {
      final k = a.target as Part;
      return ListTile(
        onTap: () => PartFormSheet.show(context, state, part: k),
        leading: Icon(
          Icons.inventory_2_outlined,
          color: k.critical ? AppColors.lightRed : AppColors.lightAmber,
        ),
        title: Text(
          k.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          'Reorder · ${k.qty} in stock, minimum ${k.min}${k.critical ? " · critical part" : ""}',
          style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
        ),
        trailing: const StatusPill(text: 'Reorder', color: PillColor.amber),
      );
    }

    return const SizedBox();
  }
}
