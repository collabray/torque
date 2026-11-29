import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../dialogs/job_form_sheet.dart';
import '../dialogs/machine_form_sheet.dart';
import '../dialogs/part_form_sheet.dart';
import '../dialogs/pm_form_sheet.dart';
import '../dialogs/settings_sheet.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'jobs_screen.dart';
import 'machine_detail_screen.dart';
import 'machines_screen.dart';
import 'parts_screen.dart';
import 'plan_screen.dart';
import 'report_screen.dart';

class MainShell extends StatelessWidget {
  final AppState state;

  const MainShell({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!state.initialized) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppColors.lightAccent),
              const SizedBox(height: 16),
              Text(
                'Loading your data…',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final d = state.derive();
    final overdueJobsCount = d.overdueJobs.length;
    final overduePmsCount = d.overduePms.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 840;

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                _buildNavigationRail(context, overdueJobsCount, overduePmsCount),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Scaffold(
                    appBar: _buildAppBar(context),
                    body: _buildCurrentView(),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: _buildAppBar(context),
          body: _buildCurrentView(),
          bottomNavigationBar: _buildBottomNav(context, overdueJobsCount, overduePmsCount),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = state.settings;

    String title;
    String subtitle;
    Widget? primaryAction;

    if (state.currentRoute == 'machine' && state.selectedMachineId != null) {
      final m = state.derive().machineById[state.selectedMachineId!];
      title = m?.name ?? 'Machine';
      subtitle = m != null ? '${m.code} · ${m.category}' : s.company;
      primaryAction = ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          minimumSize: Size.zero,
        ),
        onPressed: () => JobFormSheet.show(context, state, presetMachineId: m?.id),
        icon: const Icon(Icons.add, size: 16),
        label: const Text('New job', style: TextStyle(fontSize: 13)),
      );
    } else {
      switch (state.currentRoute) {
        case 'jobs':
          title = 'Jobs';
          subtitle = s.company;
          primaryAction = ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
            ),
            onPressed: () => JobFormSheet.show(context, state),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('New job', style: TextStyle(fontSize: 13)),
          );
          break;
        case 'plan':
          title = 'Plan';
          subtitle = s.company;
          primaryAction = ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
            ),
            onPressed: () => PmFormSheet.show(context, state),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Add task', style: TextStyle(fontSize: 13)),
          );
          break;
        case 'machines':
          title = 'Machines';
          subtitle = s.company;
          primaryAction = ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
            ),
            onPressed: () => MachineFormSheet.show(context, state),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Register machine', style: TextStyle(fontSize: 13)),
          );
          break;
        case 'parts':
          title = 'Spare parts';
          subtitle = s.company;
          primaryAction = ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
            ),
            onPressed: () => PartFormSheet.show(context, state),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Add part', style: TextStyle(fontSize: 13)),
          );
          break;
        case 'report':
          title = 'Reports';
          subtitle = s.company;
          break;
        case 'home':
        default:
          title = 'Today';
          subtitle = '${s.company} · ${DateFormat("EEEE, d MMMM").format(DateTime.now())}';
          break;
      }
    }

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: 0.5),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
            ),
          ),
        ],
      ),
      actions: [
        if (primaryAction != null) ...[
          primaryAction,
          const SizedBox(width: 8),
        ],
        IconButton(
          icon: const Icon(Icons.tune_outlined),
          tooltip: 'Settings',
          onPressed: () => SettingsSheet.show(context, state),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildCurrentView() {
    if (state.currentRoute == 'machine' && state.selectedMachineId != null) {
      return MachineDetailScreen(state: state, machineId: state.selectedMachineId!);
    }
    switch (state.currentRoute) {
      case 'jobs':
        return JobsScreen(state: state);
      case 'plan':
        return PlanScreen(state: state);
      case 'machines':
        return MachinesScreen(state: state);
      case 'parts':
        return PartsScreen(state: state);
      case 'report':
        return ReportScreen(state: state);
      case 'home':
      default:
        return HomeScreen(state: state);
    }
  }

  Widget _buildBottomNav(BuildContext context, int overdueJobs, int overduePms) {
    int activeIndex = 0;
    switch (state.currentRoute) {
      case 'jobs':
        activeIndex = 1;
        break;
      case 'plan':
        activeIndex = 2;
        break;
      case 'machines':
      case 'machine':
        activeIndex = 3;
        break;
      case 'parts':
        activeIndex = 4;
        break;
      case 'report':
        activeIndex = 5;
        break;
      case 'home':
      default:
        activeIndex = 0;
        break;
    }

    return NavigationBar(
      selectedIndex: activeIndex,
      onDestinationSelected: (idx) {
        switch (idx) {
          case 0:
            state.navigateTo('home');
            break;
          case 1:
            state.navigateTo('jobs');
            break;
          case 2:
            state.navigateTo('plan');
            break;
          case 3:
            state.navigateTo('machines');
            break;
          case 4:
            state.navigateTo('parts');
            break;
          case 5:
            state.navigateTo('report');
            break;
        }
      },
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: overdueJobs > 0
              ? Badge(label: Text(overdueJobs.toString()), child: const Icon(Icons.build_outlined))
              : const Icon(Icons.build_outlined),
          selectedIcon: const Icon(Icons.build),
          label: 'Jobs',
        ),
        NavigationDestination(
          icon: overduePms > 0
              ? Badge(label: Text(overduePms.toString()), child: const Icon(Icons.calendar_today_outlined))
              : const Icon(Icons.calendar_today_outlined),
          selectedIcon: const Icon(Icons.calendar_today),
          label: 'Plan',
        ),
        const NavigationDestination(
          icon: Icon(Icons.precision_manufacturing_outlined),
          selectedIcon: Icon(Icons.precision_manufacturing),
          label: 'Machines',
        ),
        const NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: 'Parts',
        ),
        const NavigationDestination(
          icon: Icon(Icons.insert_chart_outlined),
          selectedIcon: Icon(Icons.insert_chart),
          label: 'Reports',
        ),
      ],
    );
  }

  Widget _buildNavigationRail(BuildContext context, int overdueJobs, int overduePms) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    int activeIndex = 0;
    switch (state.currentRoute) {
      case 'jobs':
        activeIndex = 1;
        break;
      case 'plan':
        activeIndex = 2;
        break;
      case 'machines':
      case 'machine':
        activeIndex = 3;
        break;
      case 'parts':
        activeIndex = 4;
        break;
      case 'report':
        activeIndex = 5;
        break;
      case 'home':
      default:
        activeIndex = 0;
        break;
    }

    return NavigationRail(
      selectedIndex: activeIndex,
      onDestinationSelected: (idx) {
        switch (idx) {
          case 0:
            state.navigateTo('home');
            break;
          case 1:
            state.navigateTo('jobs');
            break;
          case 2:
            state.navigateTo('plan');
            break;
          case 3:
            state.navigateTo('machines');
            break;
          case 4:
            state.navigateTo('parts');
            break;
          case 5:
            state.navigateTo('report');
            break;
        }
      },
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            const Icon(Icons.settings_suggest, size: 32, color: AppColors.lightAccent),
            const SizedBox(height: 4),
            const Text('TORQUE', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 1.0)),
            Text(
              state.settings.company,
              style: TextStyle(fontSize: 10, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
            ),
          ],
        ),
      ),
      labelType: NavigationRailLabelType.all,
      destinations: [
        const NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: Text('Home'),
        ),
        NavigationRailDestination(
          icon: overdueJobs > 0
              ? Badge(label: Text(overdueJobs.toString()), child: const Icon(Icons.build_outlined))
              : const Icon(Icons.build_outlined),
          selectedIcon: const Icon(Icons.build),
          label: const Text('Jobs'),
        ),
        NavigationRailDestination(
          icon: overduePms > 0
              ? Badge(label: Text(overduePms.toString()), child: const Icon(Icons.calendar_today_outlined))
              : const Icon(Icons.calendar_today_outlined),
          selectedIcon: const Icon(Icons.calendar_today),
          label: const Text('Plan'),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.precision_manufacturing_outlined),
          selectedIcon: Icon(Icons.precision_manufacturing),
          label: Text('Machines'),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: Text('Parts'),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.insert_chart_outlined),
          selectedIcon: Icon(Icons.insert_chart),
          label: Text('Reports'),
        ),
      ],
    );
  }
}
