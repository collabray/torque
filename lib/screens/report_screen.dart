import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_charts.dart';
import '../widgets/kpi_card.dart';
import '../widgets/status_pill.dart';

class ReportScreen extends StatelessWidget {
  final AppState state;

  const ReportScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedDays = state.customReportDays ?? state.settings.periodDays;
    final d = state.derive(selectedDays);
    final s = state.settings;

    if (state.machines.isEmpty) {
      return const Center(child: Text('Register machines to generate plant reports.'));
    }

    final summaryLines = state.reportSummaryLines(selectedDays);

    // Period selector buttons
    final periodOptions = [30, 90, 180, 365];

    // Chart 1: Downtime by cause
    final catItems = d.byCategory.entries
        .map((e) => HorizontalBarItem(
              label: e.key,
              value: e.value.hours,
              displayValue: '${e.value.hours.toStringAsFixed(1)} h',
            ))
        .where((x) => x.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Chart 2: Cost by machine
    final costItems = state.machines
        .map((m) => HorizontalBarItem(
              label: m.name,
              value: d.statsByMachineId[m.id]?.cost ?? 0.0,
              displayValue: '${(d.statsByMachineId[m.id]?.cost ?? 0.0).round()}',
            ))
        .where((x) => x.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Machine performance rows
    final machinePerf = state.machines.map((m) => MapEntry(m, d.statsByMachineId[m.id]!)).toList()
      ..sort((a, b) => b.value.down.compareTo(a.value.down));

    // Repair / replace rows
    final replPerf = state.machines
        .map((m) => MapEntry(m, d.statsByMachineId[m.id]!))
        .where((x) => x.value.replaceCost > 0)
        .toList()
      ..sort((a, b) => (b.value.ratio ?? 0.0).compareTo(a.value.ratio ?? 0.0));

    // Breakdown jobs in period
    final brJobs = d.sortedJobs
        .where((j) => j.date.compareTo(d.startIsoDate) >= 0 && AppConstants.breakdownTypes.contains(j.type))
        .take(15)
        .toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // Top Action bar: Period selector & Copy / CSV buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Wrap(
              spacing: 6,
              children: periodOptions.map((days) {
                final isSelected = selectedDays == days;
                return ChoiceChip(
                  label: Text('$days d'),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) state.setCustomReportDays(days);
                  },
                );
              }).toList(),
            ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  onPressed: () {
                    final text = state.reportText(selectedDays);
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Summary copied to clipboard')),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copy summary', style: TextStyle(fontSize: 12)),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  onPressed: () {
                    final csv = state.exportJobsCsv();
                    Clipboard.setData(ClipboardData(text: csv));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Jobs CSV copied to clipboard')),
                    );
                  },
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Export CSV', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Report Article
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${s.company} · ${state.formatDateDisplay(d.startIsoDate)} to ${state.formatDateDisplay(state.formatDateIso(state.today))}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
                  ),
                ),
                const SizedBox(height: 12),

                const Text(
                  'Summary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),

                ...summaryLines.map((line) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        line,
                        style: const TextStyle(fontSize: 14, height: 1.45),
                      ),
                    )),
                const SizedBox(height: 24),

                // Key Measures
                const Text(
                  'Key measures',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.8,
                  children: [
                    KpiCard(
                      value: d.jobsInPeriod > 0 ? '${(d.plannedJobsInPeriod / d.jobsInPeriod * 100).round()}%' : '–',
                      label: 'Planned work share of all jobs',
                    ),
                    KpiCard(
                      value: d.pmCompliance != null ? '${(d.pmCompliance! * 100).round()}%' : '–',
                      label: 'PM tasks up to date',
                    ),
                    KpiCard(
                      value: '${d.openJobs.length}${d.oldestOpenJobDays > 0 ? " (${d.oldestOpenJobDays} d)" : ""}',
                      label: 'Open jobs (oldest age)',
                    ),
                    KpiCard(
                      value: d.repeatFaults.toString(),
                      label: 'Repeat faults',
                      isBad: d.repeatFaults > 0,
                    ),
                    KpiCard(
                      value: d.breakdownsWithoutCategory.toString(),
                      label: 'Breakdowns without category',
                      isBad: d.breakdownsWithoutCategory > 0,
                    ),
                    KpiCard(
                      value: s.lossPerHour > 0 ? '${s.currency} ${d.totalProductionLoss.round()}' : 'Set loss/h',
                      label: 'Estimated production loss',
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Machine Performance Table
                const Text(
                  'Machine performance',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 16,
                    columns: const [
                      DataColumn(label: Text('Machine')),
                      DataColumn(label: Text('Class')),
                      DataColumn(label: Text('Breakdowns'), numeric: true),
                      DataColumn(label: Text('Downtime h'), numeric: true),
                      DataColumn(label: Text('MTTR h'), numeric: true),
                      DataColumn(label: Text('MTBF h'), numeric: true),
                      DataColumn(label: Text('Avail %'), numeric: true),
                      DataColumn(label: Text('Cost'), numeric: true),
                    ],
                    rows: machinePerf.map((entry) {
                      final m = entry.key;
                      final st = entry.value;
                      final availStr = st.avail != null ? '${(st.avail! * 100).toStringAsFixed(1)}%' : '–';
                      return DataRow(cells: [
                        DataCell(Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text(m.code, style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkMuted : AppColors.lightMuted)),
                          ],
                        )),
                        DataCell(Text(m.crit)),
                        DataCell(Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(st.br.toString()),
                            if (st.br >= 3) ...[
                              const SizedBox(width: 4),
                              const StatusPill(text: 'Frequent', color: PillColor.red, isSmall: true),
                            ],
                          ],
                        )),
                        DataCell(Text(st.down.toStringAsFixed(1))),
                        DataCell(Text(st.br > 0 ? st.mttr.toStringAsFixed(1) : '–')),
                        DataCell(Text(st.mtbf != null ? st.mtbf!.round().toString() : '–')),
                        DataCell(Text(availStr)),
                        DataCell(Text(st.cost.round().toString())),
                      ]);
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 28),

                // Failure Patterns
                const Text(
                  'Failure patterns',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),

                if (d.patterns.isEmpty)
                  Text(
                    'No machine has failed from the same cause twice in 180 days.'
                    '${d.breakdownsWithoutCategory > 0 ? " ${d.breakdownsWithoutCategory} breakdown(s) have no cause category, so patterns may be hidden. Record the cause on every repair." : ""}',
                    style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
                  )
                else
                  ...d.patterns.map((p) {
                    final m = d.machineById[p.machineId];
                    final advice = AppConstants.failureAdvice[p.category] ?? 'Look for the root cause.';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                        border: Border(
                          left: BorderSide(color: isDark ? AppColors.darkAmber : AppColors.lightAmber, width: 4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${m != null ? m.name : "Machine"}: ${p.category}, ${p.count} times in 180 days',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${p.downtimeHours.toStringAsFixed(1)} hours lost, cost ${s.currency} ${p.cost.round()}.',
                            style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkInk : AppColors.lightInk),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            advice,
                            style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
                          ),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 28),

                // Major Causes Charts
                const Text(
                  'Major causes of lost production',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),

                HorizontalBarChart(
                  title: 'Downtime hours by cause',
                  items: catItems.take(7).toList(),
                  emptyMessage: 'No breakdown downtime in this period.',
                ),
                const SizedBox(height: 16),

                HorizontalBarChart(
                  title: 'Cost by machine, ${s.currency}',
                  items: costItems.take(7).toList(),
                  emptyMessage: 'No costs recorded in this period.',
                ),
                const SizedBox(height: 28),

                // Repair or Replace Watch Table
                const Text(
                  'Repair or replace watch',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),

                if (replPerf.isEmpty)
                  const Text('Add purchase or replacement costs to your machines to use this.')
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 16,
                      columns: const [
                        DataColumn(label: Text('Machine')),
                        DataColumn(label: Text('Repair cost'), numeric: true),
                        DataColumn(label: Text('Downtime h'), numeric: true),
                        DataColumn(label: Text('Replace cost'), numeric: true),
                        DataColumn(label: Text('Cost vs replace'), numeric: true),
                        DataColumn(label: Text('Verdict')),
                      ],
                      rows: replPerf.map((entry) {
                        final m = entry.key;
                        final st = entry.value;
                        final ratioPct = st.ratio != null ? '${(st.ratio! * 100).round()}%' : '–';

                        PillColor vColor = PillColor.green;
                        String vText = 'Keep';
                        if (st.verdict == 'review') {
                          vColor = PillColor.red;
                          vText = 'Review';
                        } else if (st.verdict == 'watch') {
                          vColor = PillColor.amber;
                          vText = 'Watch';
                        }

                        return DataRow(cells: [
                          DataCell(Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                          DataCell(Text(st.lifeCost.round().toString())),
                          DataCell(Text(st.lifeDown.toStringAsFixed(1))),
                          DataCell(Text(st.replaceCost.round().toString())),
                          DataCell(Text(ratioPct)),
                          DataCell(Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StatusPill(text: vText, color: vColor),
                              if (st.rising) ...[
                                const SizedBox(width: 4),
                                const StatusPill(text: 'Rising failures', color: PillColor.amber, isSmall: true),
                              ],
                            ],
                          )),
                        ]);
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 28),

                // Work by technician
                const Text(
                  'Work by technician',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),

                if (d.byTechnician.isEmpty)
                  const Text('No jobs have a technician recorded.')
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Technician')),
                        DataColumn(label: Text('Jobs'), numeric: true),
                        DataColumn(label: Text('Completed'), numeric: true),
                        DataColumn(label: Text('Completed late'), numeric: true),
                        DataColumn(label: Text('Downtime h'), numeric: true),
                      ],
                      rows: d.byTechnician.entries.map((entry) {
                        final t = entry.value;
                        return DataRow(cells: [
                          DataCell(Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600))),
                          DataCell(Text(t.totalJobs.toString())),
                          DataCell(Text(t.completedJobs.toString())),
                          DataCell(Text(t.lateJobs.toString())),
                          DataCell(Text(t.downtimeHours.toStringAsFixed(1))),
                        ]);
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 28),

                // Breakdowns in period
                const Text(
                  'Breakdowns in the period',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),

                if (brJobs.isEmpty)
                  const Text('No breakdowns recorded in this period.')
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Machine')),
                        DataColumn(label: Text('Problem')),
                        DataColumn(label: Text('Cause')),
                        DataColumn(label: Text('Who')),
                        DataColumn(label: Text('Hours'), numeric: true),
                      ],
                      rows: brJobs.map((j) {
                        final m = d.machineById[j.machine];
                        return DataRow(cells: [
                          DataCell(Text(state.formatDateDisplay(j.date))),
                          DataCell(Text(m?.name ?? "")),
                          DataCell(Text(j.desc)),
                          DataCell(Text(j.cat.isNotEmpty ? j.cat : (j.cause.isNotEmpty ? j.cause : "–"))),
                          DataCell(Text(j.tech)),
                          DataCell(Text(j.downtime.toStringAsFixed(1))),
                        ]);
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 28),

                // Definitions
                const Text('Definitions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 4),
                Text(
                  'MTTR is average repair time for breakdowns. MTBF is scheduled hours minus downtime, divided by breakdowns. Availability is scheduled hours minus downtime, divided by scheduled hours. Scheduled hours assume ${s.hoursPerDay} hours a day, ${s.daysPerWeek} days a week.',
                  style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted, height: 1.4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
