import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../dialogs/job_form_sheet.dart';
import '../dialogs/machine_form_sheet.dart';
import '../dialogs/part_form_sheet.dart';
import '../dialogs/pm_done_sheet.dart';
import '../dialogs/pm_form_sheet.dart';
import '../models/derived_stats.dart';
import '../models/job.dart';
import '../models/machine.dart';
import '../models/part.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_charts.dart';
import '../widgets/kpi_card.dart';
import '../widgets/meter_bar.dart';
import '../widgets/status_pill.dart';

class MachineDetailScreen extends StatelessWidget {
  final AppState state;
  final String machineId;

  const MachineDetailScreen({
    super.key,
    required this.state,
    required this.machineId,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final d = state.derive();
    final m = d.machineById[machineId];

    if (m == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Machine not found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => state.navigateTo('machines'),
              child: const Text('Back to machines'),
            ),
          ],
        ),
      );
    }

    final st = d.statsByMachineId[m.id] ?? MachineStats();
    final s = state.settings;

    final tabs = [
      {'key': 'overview', 'label': 'Overview'},
      {'key': 'history', 'label': 'History'},
      {'key': 'schedule', 'label': 'Schedule'},
      {'key': 'parts', 'label': 'Parts and cost'},
      {'key': 'details', 'label': 'Details'},
    ];

    return Column(
      children: [
        // Sub-header with back button & quick stats
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      minimumSize: Size.zero,
                    ),
                    onPressed: () => state.navigateTo('machines'),
                    icon: const Icon(Icons.arrow_back, size: 16),
                    label: const Text('All machines', style: TextStyle(fontSize: 12)),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                    ),
                    onPressed: () => JobFormSheet.show(context, state, presetMachineId: m.id),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('New job', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${m.code} · ${m.category.isNotEmpty ? m.category : "No category"}'
                          '${m.location.isNotEmpty ? " · ${m.location}" : ""}',
                          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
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
              const SizedBox(height: 12),

              // Tab selector
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: tabs.map((t) {
                    final isSelected = state.machineTab == t['key'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(t['label']!),
                        selected: isSelected,
                        onSelected: (val) {
                          if (val) state.setMachineTab(t['key']!);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const Divider(),

        // Tab Body
        Expanded(
          child: _buildActiveTab(context, m, st, s, d),
        ),
      ],
    );
  }

  Widget _buildActiveTab(BuildContext context, Machine m, MachineStats st, dynamic s, DerivedData d) {
    switch (state.machineTab) {
      case 'history':
        return _buildHistoryTab(context, m, st, s, d);
      case 'schedule':
        return _buildScheduleTab(context, m, st, s, d);
      case 'parts':
        return _buildPartsTab(context, m, st, s, d);
      case 'details':
        return _buildDetailsTab(context, m, st, s, d);
      case 'overview':
      default:
        return _buildOverviewTab(context, m, st, s, d);
    }
  }

  // --- OVERVIEW TAB ---
  Widget _buildOverviewTab(BuildContext context, Machine m, MachineStats st, dynamic s, DerivedData d) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rem = state.reminders(m, d);
    final jobs = d.sortedJobs.where((j) => j.machine == m.id).toList();

    // Downtime by cause
    final causeDowntime = <String, double>{};
    for (final j in jobs) {
      if (AppConstants.breakdownTypes.contains(j.type)) {
        final c = j.cat.isNotEmpty ? j.cat : 'Not recorded';
        causeDowntime[c] = (causeDowntime[c] ?? 0.0) + j.downtime;
      }
    }
    final causeItems = causeDowntime.entries
        .map((e) => HorizontalBarItem(
              label: e.key,
              value: e.value,
              displayValue: '${e.value.toStringAsFixed(1)} h',
            ))
        .where((x) => x.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Reminders
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('REMINDERS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            Text('${rem.length} ${rem.length == 1 ? "item" : "items"}',
                style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted)),
          ],
        ),
        const SizedBox(height: 8),
        if (rem.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isDark ? AppColors.darkLine : AppColors.lightLine),
            ),
            child: const Text('Nothing due: No overdue work, PM tasks due this week, or low spare parts for this machine.'),
          )
        else
          Card(
            child: Column(
              children: rem.map((r) => _buildReminderRow(context, r, d)).toList(),
            ),
          ),
        const SizedBox(height: 20),

        // KPIs Last X days
        Text('LAST ${d.periodDays} DAYS', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.8,
          children: [
            KpiCard(value: st.avail != null ? '${(st.avail! * 100).toStringAsFixed(1)}%' : '–', label: 'Availability'),
            KpiCard(value: st.br.toString(), label: 'Breakdowns'),
            KpiCard(value: st.down.toStringAsFixed(1), unit: 'h', label: 'Downtime hours'),
            KpiCard(value: st.mtbf != null ? st.mtbf!.round().toString() : 'None', unit: st.mtbf != null ? 'h' : '', label: 'MTBF (time between failures)'),
            KpiCard(value: st.br > 0 ? st.mttr.toStringAsFixed(1) : '–', unit: st.br > 0 ? 'h' : '', label: 'MTTR (avg repair time)'),
            KpiCard(value: st.cost.round().toString(), unit: state.settings.currency, label: 'Maintenance cost'),
          ],
        ),
        const SizedBox(height: 20),

        // Repair or Replace Panel
        _buildRepairReplacePanel(context, m, st),
        const SizedBox(height: 20),

        // What keeps breaking it
        HorizontalBarChart(
          title: 'What keeps breaking it (downtime hours by cause)',
          items: causeItems.take(6).toList(),
          emptyMessage: 'No breakdown downtime recorded yet. Record the cause on each repair to find the pattern.',
        ),
        const SizedBox(height: 20),

        // Recent Activity
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('RECENT ACTIVITY', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            TextButton(
              onPressed: () => state.setMachineTab('history'),
              child: const Text('All history', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (jobs.isEmpty)
          const Text('No jobs for this machine yet.')
        else
          Card(
            child: Column(
              children: jobs.take(4).map((j) {
                return ListTile(
                  onTap: () => JobFormSheet.show(context, state, job: j),
                  title: Text(j.desc, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text('${j.workOrderNo} · ${state.formatDateDisplay(j.date)} · ${j.type}'),
                  trailing: StatusPill.fromStatus(j.status),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildReminderRow(BuildContext context, AttentionItem r, DerivedData d) {
    if (r.kind == 'text') {
      return ListTile(
        leading: const Icon(Icons.info_outline, color: AppColors.lightAmber),
        title: Text(r.text, style: const TextStyle(fontSize: 13)),
      );
    }
    if (r.kind == 'pm') {
      final p = r.target as PmTaskWithInfo;
      return ListTile(
        onTap: () => PmFormSheet.show(context, state, task: p.task),
        leading: Icon(Icons.calendar_today_outlined, color: p.info.status == 'overdue' ? AppColors.lightRed : AppColors.lightAmber),
        title: Text(p.task.task, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        subtitle: Text('PM task · ${p.task.freq}'),
        trailing: StatusPill(
          text: p.info.displayText,
          color: p.info.status == 'overdue' ? PillColor.red : PillColor.amber,
        ),
      );
    }
    if (r.kind == 'job') {
      final j = r.target as Job;
      final f = state.jobFlag(j);
      return ListTile(
        onTap: () => JobFormSheet.show(context, state, job: j),
        leading: Icon(Icons.build_outlined, color: f == 'overdue' ? AppColors.lightRed : AppColors.lightAmber),
        title: Text(j.desc, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        subtitle: Text('${j.workOrderNo} · ${state.formatDateDisplay(j.date)}'),
        trailing: StatusPill.fromStatus(j.status),
      );
    }
    if (r.kind == 'part') {
      final k = r.target as Part;
      return ListTile(
        onTap: () => PartFormSheet.show(context, state, part: k),
        leading: const Icon(Icons.inventory_2_outlined, color: AppColors.lightAmber),
        title: Text(k.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        subtitle: Text('Reorder: ${k.qty} in stock, min ${k.min}'),
        trailing: const StatusPill(text: 'Reorder', color: PillColor.amber),
      );
    }
    return const SizedBox();
  }

  Widget _buildRepairReplacePanel(BuildContext context, Machine m, MachineStats st) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (st.replaceCost <= 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('REPAIR OR REPLACE', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 0.5)),
              const SizedBox(height: 6),
              const Text('Add purchase or replacement cost in machine details to see whether it is still worth repairing.'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => MachineFormSheet.show(context, state, machine: m),
                child: const Text('Add costs'),
              ),
            ],
          ),
        ),
      );
    }

    final ratio = st.ratio ?? 0.0;
    final pctStr = '${(ratio * 100).round()}%';

    Color verdictColor;
    String verdictText;
    MeterStatus meterStatus;

    if (st.verdict == 'review') {
      verdictColor = isDark ? AppColors.darkRed : AppColors.lightRed;
      verdictText = 'Review repair or replace. Maintenance and downtime cost now equal $pctStr of the replacement cost.';
      meterStatus = MeterStatus.bad;
    } else if (st.verdict == 'watch') {
      verdictColor = isDark ? AppColors.darkAmber : AppColors.lightAmber;
      verdictText = 'Keep watching. Maintenance and downtime cost is $pctStr of replacement cost. Above 50% is a common review point.';
      meterStatus = MeterStatus.warn;
    } else {
      verdictColor = isDark ? AppColors.darkGreen : AppColors.lightGreen;
      verdictText = 'Worth repairing. Maintenance and downtime cost is $pctStr of replacement cost.';
      meterStatus = MeterStatus.ok;
    }

    if (st.rising) {
      verdictText += ' Breakdowns are also rising.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('REPAIR OR REPLACE', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 0.5)),
            const SizedBox(height: 12),

            _buildDetailRow('Repair & parts cost', '${state.settings.currency} ${st.lifeCost.round()}'),
            _buildDetailRow('Downtime hours', '${st.lifeDown.toStringAsFixed(1)} h'),
            _buildDetailRow('Production loss estimate',
                state.settings.lossPerHour > 0 ? '${state.settings.currency} ${st.loss.round()}' : 'Set loss per hour in Settings'),
            _buildDetailRow('Replacement cost', '${state.settings.currency} ${st.replaceCost.round()}'),
            if (st.age != null)
              _buildDetailRow('Machine age', '${st.age!.toStringAsFixed(1)} years${st.lifeUsed != null ? " (${(st.lifeUsed! * 100).round()}% of expected life)" : ""}'),

            const SizedBox(height: 12),
            MeterBar(
              progress: ratio,
              status: meterStatus,
              height: 8,
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: verdictColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Icon(st.verdict == 'ok' ? Icons.check_circle : Icons.warning_amber_rounded, size: 20, color: verdictColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      verdictText,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: verdictColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HISTORY TAB ---
  Widget _buildHistoryTab(BuildContext context, Machine m, MachineStats st, dynamic s, DerivedData d) {
    final jobs = d.sortedJobs.where((j) => j.machine == m.id).toList();

    final filtered = jobs.where((j) {
      if (state.historyFilter == 'br') return AppConstants.breakdownTypes.contains(j.type);
      if (state.historyFilter == 'pm') return !AppConstants.breakdownTypes.contains(j.type);
      return true;
    }).toList();

    double totalDown = 0.0;
    double totalCost = 0.0;
    int breakdowns = 0;
    for (final j in jobs) {
      totalDown += j.downtime;
      totalCost += j.totalCost;
      if (AppConstants.breakdownTypes.contains(j.type)) breakdowns++;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: KpiCard(value: jobs.length.toString(), label: 'Jobs ($breakdowns breakdowns)')),
            const SizedBox(width: 10),
            Expanded(child: KpiCard(value: totalDown.toStringAsFixed(1), unit: 'h', label: 'Total downtime')),
            const SizedBox(width: 10),
            Expanded(child: KpiCard(value: totalCost.round().toString(), unit: state.settings.currency, label: 'Total cost')),
          ],
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: state.historyFilter == 'all',
              onSelected: (v) => state.setHistoryFilter('all'),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Breakdowns'),
              selected: state.historyFilter == 'br',
              onSelected: (v) => state.setHistoryFilter('br'),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Maintenance'),
              selected: state.historyFilter == 'pm',
              onSelected: (v) => state.setHistoryFilter('pm'),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No history matching filter.')),
          )
        else
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (ctx, i) => const Divider(),
              itemBuilder: (ctx, i) {
                final j = filtered[i];
                final isBr = AppConstants.breakdownTypes.contains(j.type);
                return ListTile(
                  onTap: () => JobFormSheet.show(context, state, job: j),
                  leading: Container(
                    width: 4,
                    height: 36,
                    color: isBr ? AppColors.lightRed : AppColors.lightGreen,
                  ),
                  title: Text(j.desc, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text(
                    '${j.type} · ${state.formatDateDisplay(j.date)}'
                    '${j.tech.isNotEmpty ? " · ${j.tech}" : ""}'
                    '${j.cat.isNotEmpty ? " · ${j.cat}" : ""}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${j.downtime.toStringAsFixed(1)} h', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      Text('${j.totalCost.round()}', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  // --- SCHEDULE TAB ---
  Widget _buildScheduleTab(BuildContext context, Machine m, MachineStats st, dynamic s, DerivedData d) {
    final pms = d.pmsWithInfo.where((p) => p.task.machine == m.id).toList();
    final schedJobs = d.openJobs.where((j) => j.machine == m.id && j.sched.isNotEmpty).toList()
      ..sort((a, b) => a.sched.compareTo(b.sched));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('PREVENTIVE MAINTENANCE PLAN', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
              ),
              onPressed: () => PmFormSheet.show(context, state, presetMachineId: m.id),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add task', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (pms.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No tasks planned for this machine. Add routine checks to track maintenance.'),
            ),
          )
        else
          Card(
            child: Column(
              children: pms.map((p) {
                return ListTile(
                  onTap: () => PmFormSheet.show(context, state, task: p.task),
                  title: Text(p.task.task, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text('${p.task.freq}${p.task.last.isNotEmpty ? " · last done ${state.formatDateDisplay(p.task.last)}" : ""}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusPill(
                        text: p.info.displayText,
                        color: p.info.status == 'overdue'
                            ? PillColor.red
                            : (p.info.status == 'soon' ? PillColor.amber : PillColor.green),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                        ),
                        onPressed: () => PmDoneSheet.show(context, state, p.task),
                        child: const Text('Done', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 24),

        const Text('SCHEDULED JOBS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        if (schedJobs.isEmpty)
          const Text('No open jobs have a scheduled date.')
        else
          Card(
            child: Column(
              children: schedJobs.map((j) {
                return ListTile(
                  onTap: () => JobFormSheet.show(context, state, job: j),
                  title: Text(j.desc, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text('${j.workOrderNo} · Sched: ${state.formatDateDisplay(j.sched)} · ${j.priority}'),
                  trailing: StatusPill.fromStatus(j.status),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  // --- PARTS AND COST TAB ---
  Widget _buildPartsTab(BuildContext context, Machine m, MachineStats st, dynamic s, DerivedData d) {
    final jobs = d.sortedJobs.where((j) => j.machine == m.id).toList();
    final parts = state.parts.where((k) => k.machine == m.id).toList();

    double totalParts = 0.0;
    double totalLabour = 0.0;
    final partsUsage = <String, Map<String, dynamic>>{};

    for (final j in jobs) {
      totalParts += j.partsCost;
      totalLabour += j.labourCost;
      for (final u in j.partsUsed) {
        final rec = partsUsage.putIfAbsent(u.name, () => {'qty': 0, 'cost': 0.0, 'last': ''});
        rec['qty'] = (rec['qty'] as int) + u.qty;
        rec['cost'] = (rec['cost'] as double) + u.totalCost;
        if (j.date.compareTo(rec['last'] as String) > 0) {
          rec['last'] = j.date;
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: KpiCard(value: totalParts.round().toString(), unit: state.settings.currency, label: 'Parts cost')),
            const SizedBox(width: 10),
            Expanded(child: KpiCard(value: totalLabour.round().toString(), unit: state.settings.currency, label: 'Labour cost')),
            const SizedBox(width: 10),
            Expanded(child: KpiCard(value: (totalParts + totalLabour).round().toString(), unit: state.settings.currency, label: 'Total cost')),
          ],
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('SPARE PARTS FOR THIS MACHINE', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
              ),
              onPressed: () => PartFormSheet.show(context, state, presetMachineId: m.id),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add part', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (parts.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No spare parts listed for this machine.'),
            ),
          )
        else
          Card(
            child: Column(
              children: parts.map((k) {
                return ListTile(
                  onTap: () => PartFormSheet.show(context, state, part: k),
                  title: Text(k.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text('${k.qty} in stock, min ${k.min}${k.critical ? " · Critical" : ""}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusPill(text: k.isReorder ? 'Reorder' : 'OK', color: k.isReorder ? PillColor.amber : PillColor.green),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.remove, size: 18),
                        onPressed: () => state.updatePartQty(k.id, -1),
                      ),
                      Text('${k.qty}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add, size: 18),
                        onPressed: () => state.updatePartQty(k.id, 1),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 24),

        const Text('PARTS USED SO FAR', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
        const SizedBox(height: 8),

        if (partsUsage.isEmpty)
          const Text('No parts recorded against jobs for this machine yet.')
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Part')),
                DataColumn(label: Text('Qty'), numeric: true),
                DataColumn(label: Text('Cost'), numeric: true),
                DataColumn(label: Text('Last used')),
              ],
              rows: partsUsage.entries.map((e) {
                return DataRow(cells: [
                  DataCell(Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text(e.value['qty'].toString())),
                  DataCell(Text((e.value['cost'] as double).round().toString())),
                  DataCell(Text(state.formatDateDisplay(e.value['last'] as String))),
                ]);
              }).toList(),
            ),
          ),
      ],
    );
  }

  // --- DETAILS TAB ---
  Widget _buildDetailsTab(BuildContext context, Machine m, MachineStats st, dynamic s, DerivedData d) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => MachineFormSheet.show(context, state, machine: m),
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Edit details'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDetailRow('Machine ID', m.code),
                _buildDetailRow('Name', m.name),
                _buildDetailRow('Category', m.category),
                _buildDetailRow('Manufacturer', m.make),
                _buildDetailRow('Model', m.model),
                _buildDetailRow('Serial number', m.serial),
                _buildDetailRow('Year made', m.year),
                _buildDetailRow('Rated power', m.power),
                _buildDetailRow('Location', m.location),
                _buildDetailRow('Criticality', 'Class ${m.crit}: ${AppConstants.criticalityMeanings[m.crit] ?? ""}'),
                _buildDetailRow('Status', m.status),
                _buildDetailRow('Purchased', state.formatDateDisplay(m.purchaseDate)),
                _buildDetailRow('Purchase cost', m.purchaseCost > 0 ? '${state.settings.currency} ${m.purchaseCost.round()}' : ''),
                _buildDetailRow('Replacement cost', m.replaceCost > 0 ? '${state.settings.currency} ${m.replaceCost.round()}' : ''),
                _buildDetailRow('Expected life', m.lifeYears > 0 ? '${m.lifeYears.round()} years' : ''),
                _buildDetailRow('Supplier', m.supplier),
                _buildDetailRow('Supplier contact', m.supplierContact),
                _buildDetailRow('Notes', m.notes),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        const Text('DOCUMENTS ON FILE', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
        const SizedBox(height: 8),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: AppConstants.documentTypes.entries.map((entry) {
            final isOn = m.docs[entry.key] == true;
            return FilterChip(
              label: Text(entry.value),
              selected: isOn,
              avatar: Icon(isOn ? Icons.check : Icons.add, size: 16),
              onSelected: (val) {
                state.toggleMachineDoc(m.id, entry.key);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        Text(
          'Where manuals are kept: ${m.docNote.isNotEmpty ? m.docNote : "not recorded"}',
          style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.lightMuted, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'Not recorded',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: value.isNotEmpty ? null : AppColors.lightMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
