import '../constants/app_constants.dart';
import 'app_settings.dart';
import 'job.dart';
import 'machine.dart';
import 'part.dart';
import 'pm_task.dart';

class PmInfo {
  final String status; // 'overdue', 'soon', 'ok', 'none'
  final DateTime? nextDate;
  final int? daysLeft;
  final String displayText;

  const PmInfo({
    required this.status,
    this.nextDate,
    this.daysLeft,
    required this.displayText,
  });
}

class MachineStats {
  int jobs = 0;
  int br = 0; // breakdowns in period
  double down = 0.0; // downtime hours in period
  double bdown = 0.0; // breakdown downtime hours in period
  int open = 0; // open jobs
  int pmOver = 0; // overdue PMs
  double cost = 0.0; // total cost in period
  Map<String, int> causes = {}; // cause category -> count
  Map<String, double> causeDowntime = {};
  double lifeCost = 0.0;
  double lifeDown = 0.0;
  int lifeBr = 0;
  int br90 = 0;
  int brPrev = 0;

  double mttr = 0.0;
  double? mtbf;
  double? avail;
  double replaceCost = 0.0;
  double loss = 0.0;
  double tco = 0.0;
  double? ratio;
  String verdict = 'unknown'; // 'review', 'watch', 'ok', 'unknown'
  bool rising = false;
  double? age;
  double? lifeUsed;
}

class FailurePattern {
  final String machineId;
  final String category;
  int count;
  double downtimeHours;
  double cost;
  List<Job> jobs;

  FailurePattern({
    required this.machineId,
    required this.category,
    this.count = 0,
    this.downtimeHours = 0.0,
    this.cost = 0.0,
    List<Job>? jobs,
  }) : jobs = jobs ?? [];
}

class AttentionItem {
  final double severity;
  final String kind; // 'job', 'pm', 'part', 'text'
  final dynamic target; // Job, PmTaskWithInfo, Part, or null
  final String text;

  const AttentionItem({
    required this.severity,
    required this.kind,
    this.target,
    this.text = '',
  });
}

class PmTaskWithInfo {
  final PmTask task;
  final PmInfo info;

  const PmTaskWithInfo({
    required this.task,
    required this.info,
  });
}

class TechStats {
  int totalJobs = 0;
  int completedJobs = 0;
  int lateJobs = 0;
  double downtimeHours = 0.0;
}

class CategoryBreakdown {
  int count = 0;
  double hours = 0.0;
}

class DerivedData {
  final AppSettings settings;
  final int periodDays;
  final String startIsoDate;
  final double scheduledHoursPerMachine;
  final Map<String, Machine> machineById;
  final Map<String, MachineStats> statsByMachineId;
  final List<Job> sortedJobs;
  final List<PmTaskWithInfo> pmsWithInfo;
  final int totalMachines;
  final double totalDowntime;
  final int totalBreakdowns;
  final double? plantAvailability;
  final double? plantMttr;
  final double? plantMtbf;
  final List<Job> overdueJobs;
  final List<Job> openJobs;
  final List<Job> urgentOpenJobs;
  final List<Part> partsToReorder;
  final List<PmTaskWithInfo> overduePms;
  final List<PmTaskWithInfo> soonPms;
  final double? pmCompliance;
  final double totalCost;
  final double partsCost;
  final double labourCost;
  final int repeatFaults;
  final int jobsInPeriod;
  final int plannedJobsInPeriod;
  final int breakdownsWithoutCategory;
  final Map<String, CategoryBreakdown> byCategory;
  final Map<String, TechStats> byTechnician;
  final List<FailurePattern> patterns;
  final int oldestOpenJobDays;
  final double totalProductionLoss;

  const DerivedData({
    required this.settings,
    required this.periodDays,
    required this.startIsoDate,
    required this.scheduledHoursPerMachine,
    required this.machineById,
    required this.statsByMachineId,
    required this.sortedJobs,
    required this.pmsWithInfo,
    required this.totalMachines,
    required this.totalDowntime,
    required this.totalBreakdowns,
    this.plantAvailability,
    this.plantMttr,
    this.plantMtbf,
    required this.overdueJobs,
    required this.openJobs,
    required this.urgentOpenJobs,
    required this.partsToReorder,
    required this.overduePms,
    required this.soonPms,
    this.pmCompliance,
    required this.totalCost,
    required this.partsCost,
    required this.labourCost,
    required this.repeatFaults,
    required this.jobsInPeriod,
    required this.plannedJobsInPeriod,
    required this.breakdownsWithoutCategory,
    required this.byCategory,
    required this.byTechnician,
    required this.patterns,
    required this.oldestOpenJobDays,
    required this.totalProductionLoss,
  });
}
