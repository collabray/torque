import 'package:flutter/material.dart';
import '../dialogs/job_form_sheet.dart';
import '../models/job.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/filter_chips.dart';
import '../widgets/status_pill.dart';

class JobsScreen extends StatelessWidget {
  final AppState state;

  const JobsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final d = state.derive();

    final allCount = d.sortedJobs.length;
    final openCount = d.openJobs.length;
    final overdueCount = d.overdueJobs.length;
    final doneCount = allCount - openCount;

    final filterOptions = [
      FilterChipOption(key: 'all', label: 'All', count: allCount),
      FilterChipOption(key: 'open', label: 'Open', count: openCount),
      FilterChipOption(key: 'overdue', label: 'Overdue', count: overdueCount),
      FilterChipOption(key: 'done', label: 'Completed', count: doneCount),
    ];

    // Filter jobs
    final q = state.jobQuery.trim().toLowerCase();
    final filtered = d.sortedJobs.where((j) {
      if (state.jobFilter == 'open' && j.status == 'Completed') return false;
      if (state.jobFilter == 'done' && j.status != 'Completed') return false;
      if (state.jobFilter == 'overdue' && state.jobFlag(j) != 'overdue') return false;

      if (q.isEmpty) return true;
      final m = d.machineById[j.machine];
      final searchable = '${j.desc} ${j.cause} ${j.cat} ${j.tech} ${j.type} ${j.workOrderNo} ${m?.name ?? ""}'.toLowerCase();
      return searchable.contains(q);
    }).toList();

    // Sort by jobScore
    filtered.sort((a, b) {
      final sa = state.jobScore(a, d);
      final sb = state.jobScore(b, d);
      final diff = sa.compareTo(sb);
      if (diff != 0) return diff;
      return b.no.compareTo(a.no);
    });

    return Column(
      children: [
        // Top filter bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              TorqueFilterChips(
                options: filterOptions,
                selectedKey: state.jobFilter,
                onSelected: (key) => state.setJobFilter(key),
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (val) => state.setJobQuery(val),
                decoration: InputDecoration(
                  hintText: 'Search by problem, machine, cause or person',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: state.jobQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => state.setJobQuery(''),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),

        // List
        Expanded(
          child: state.jobs.isEmpty
              ? _buildEmptyNoJobs(context)
              : filtered.isEmpty
                  ? const Center(child: Text('No matching jobs. Try another filter or search.'))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: filtered.length,
                      separatorBuilder: (ctx, i) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        return _buildJobCard(context, filtered[i], d);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildEmptyNoJobs(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.build_circle_outlined, size: 54, color: AppColors.lightMuted),
            const SizedBox(height: 16),
            const Text(
              'No jobs yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Raise a job for every repair, service or inspection. Record the cause, who did it and the downtime when it is done.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => JobFormSheet.show(context, state),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New job'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, Job j, DerivedData d) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final m = d.machineById[j.machine];
    final flag = state.jobFlag(j);

    Color stripeColor;
    switch (j.priority) {
      case 'Urgent':
        stripeColor = isDark ? AppColors.darkRed : AppColors.lightRed;
        break;
      case 'High':
        stripeColor = isDark ? AppColors.darkAmber : AppColors.lightAmber;
        break;
      case 'Regular':
        stripeColor = isDark ? AppColors.darkBlue : AppColors.lightBlue;
        break;
      case 'Low':
      default:
        stripeColor = isDark ? AppColors.darkGrey : AppColors.lightGrey;
        break;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => JobFormSheet.show(context, state, job: j),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: stripeColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              j.desc.isNotEmpty ? j.desc : '(no description)',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusPill.fromStatus(j.status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${j.workOrderNo} · ${m != null ? m.name : "Unknown machine"}'
                              '${(m != null && m.crit == "A") ? " · Class A" : ""}'
                              ' · ${state.formatDateDisplay(j.date)}'
                              '${j.tech.isNotEmpty ? " · ${j.tech}" : ""}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
                              ),
                            ),
                          ),
                          if (flag == 'overdue')
                            const StatusPill(text: 'Overdue', color: PillColor.red, isSmall: true)
                          else if (flag == 'late')
                            const StatusPill(text: 'Completed late', color: PillColor.amber, isSmall: true),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
