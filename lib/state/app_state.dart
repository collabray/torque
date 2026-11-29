import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../models/app_settings.dart';
import '../models/derived_stats.dart';
import '../models/job.dart';
import '../models/machine.dart';
import '../models/part.dart';
import '../models/pm_task.dart';
import '../services/sample_data.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  final StorageService _storageService = StorageService();

  bool _initialized = false;
  bool get initialized => _initialized;

  // Primary Collections
  Map<String, Machine> _machines = {};
  Map<String, Job> _jobs = {};
  Map<String, PmTask> _pmTasks = {};
  Map<String, Part> _parts = {};
  AppSettings _settings = const AppSettings();

  // Navigation State
  String _currentRoute = 'home';
  String? _selectedMachineId;
  String _machineTab = 'overview';

  // Filters & Search queries
  String _jobFilter = 'all'; // all, open, overdue, done
  String _jobQuery = '';
  String _machineFilter = 'all'; // all, A, attn, repair
  String _machineQuery = '';
  String _planMachineId = '';
  String _historyFilter = 'all'; // all, br, pm
  int? _customReportDays;

  // Getters
  List<Machine> get machines => _machines.values.toList();
  List<Job> get jobs => _jobs.values.toList();
  List<PmTask> get pmTasks => _pmTasks.values.toList();
  List<Part> get parts => _parts.values.toList();
  AppSettings get settings => _settings;

  String get currentRoute => _currentRoute;
  String? get selectedMachineId => _selectedMachineId;
  String get machineTab => _machineTab;

  String get jobFilter => _jobFilter;
  String get jobQuery => _jobQuery;
  String get machineFilter => _machineFilter;
  String get machineQuery => _machineQuery;
  String get planMachineId => _planMachineId;
  String get historyFilter => _historyFilter;
  int? get customReportDays => _customReportDays;

  bool get hasSampleData {
    return _machines.values.any((m) => m.sample) ||
        _jobs.values.any((j) => j.sample) ||
        _pmTasks.values.any((p) => p.sample) ||
        _parts.values.any((k) => k.sample);
  }

  // Helper date tools
  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime? parseDate(String? s) {
    if (s == null || s.trim().isEmpty) return null;
    try {
      final parts = s.split('-').map(int.parse).toList();
      if (parts.length == 3) {
        return DateTime(parts[0], parts[1], parts[2]);
      }
      return DateTime.parse(s);
    } catch (_) {
      return null;
    }
  }

  String formatDateIso(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);

  String formatDateDisplay(String? iso) {
    if (iso == null || iso.isEmpty) return 'Not recorded';
    final dt = parseDate(iso);
    if (dt == null) return iso;
    return DateFormat('d MMM yyyy').format(dt);
  }

  int diffInDays(DateTime a, DateTime b) {
    return ((a.millisecondsSinceEpoch - b.millisecondsSinceEpoch) / 86400000).round();
  }

  DateTime addDays(DateTime d, int days) {
    return d.add(Duration(days: days));
  }

  // --- INITIALIZATION ---
  Future<void> init() async {
    final raw = await _storageService.loadData();

    if (raw['machines'] is Map) {
      final m = raw['machines'] as Map;
      _machines = {};
      m.forEach((k, v) {
        if (v is Map) {
          _machines[k.toString()] = Machine.fromJson(Map<String, dynamic>.from(v), k.toString());
        }
      });
    }

    if (raw['jobs'] is Map) {
      final j = raw['jobs'] as Map;
      _jobs = {};
      j.forEach((k, v) {
        if (v is Map) {
          _jobs[k.toString()] = Job.fromJson(Map<String, dynamic>.from(v), k.toString());
        }
      });
    }

    if (raw['pm'] is Map) {
      final p = raw['pm'] as Map;
      _pmTasks = {};
      p.forEach((k, v) {
        if (v is Map) {
          _pmTasks[k.toString()] = PmTask.fromJson(Map<String, dynamic>.from(v), k.toString());
        }
      });
    }

    if (raw['parts'] is Map) {
      final pr = raw['parts'] as Map;
      _parts = {};
      pr.forEach((k, v) {
        if (v is Map) {
          _parts[k.toString()] = Part.fromJson(Map<String, dynamic>.from(v), k.toString());
        }
      });
    }

    if (raw['settings'] is Map) {
      final s = raw['settings'] as Map;
      if (s['main'] is Map) {
        _settings = AppSettings.fromJson(Map<String, dynamic>.from(s['main'] as Map));
      }
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final payload = {
      'machines': _machines.map((k, v) => MapEntry(k, v.toJson())),
      'jobs': _jobs.map((k, v) => MapEntry(k, v.toJson())),
      'pm': _pmTasks.map((k, v) => MapEntry(k, v.toJson())),
      'parts': _parts.map((k, v) => MapEntry(k, v.toJson())),
      'settings': {'main': _settings.toJson()},
    };
    await _storageService.saveData(payload);
  }

  // --- NAVIGATION ---
  void navigateTo(String route, {String? machineId}) {
    _currentRoute = route;
    if (route == 'machine' && machineId != null) {
      _selectedMachineId = machineId;
      _machineTab = 'overview';
    } else if (route != 'machine') {
      _selectedMachineId = null;
    }
    notifyListeners();
  }

  void setMachineTab(String tab) {
    _machineTab = tab;
    notifyListeners();
  }

  void setJobFilter(String filter) {
    _jobFilter = filter;
    notifyListeners();
  }

  void setJobQuery(String q) {
    _jobQuery = q;
    notifyListeners();
  }

  void setMachineFilter(String filter) {
    _machineFilter = filter;
    notifyListeners();
  }

  void setMachineQuery(String q) {
    _machineQuery = q;
    notifyListeners();
  }

  void setPlanMachineId(String mid) {
    _planMachineId = mid;
    notifyListeners();
  }

  void setHistoryFilter(String f) {
    _historyFilter = f;
    notifyListeners();
  }

  void setCustomReportDays(int? days) {
    _customReportDays = days;
    notifyListeners();
  }

  // --- DERIVED LOGIC & FORMULAS ---

  DateTime jobDue(Job j) {
    final parsed = parseDate(j.date) ?? today;
    final target = AppConstants.targetDays[j.priority] ?? 7;
    return addDays(parsed, target);
  }

  String jobFlag(Job j) {
    if (j.date.isEmpty) return 'open';
    final due = formatDateIso(jobDue(j));
    if (j.status == 'Completed') {
      if (j.done.isNotEmpty && j.done.compareTo(due) > 0) {
        return 'late';
      }
      return 'ontime';
    }
    return due.compareTo(formatDateIso(today)) < 0 ? 'overdue' : 'open';
  }

  PmInfo pmInfo(PmTask p) {
    final interval = AppConstants.frequencies[p.freq] ?? 0;
    if (p.last.isEmpty || interval == 0) {
      return const PmInfo(
        status: 'none',
        displayText: 'Set a last done date',
      );
    }

    final lastDate = parseDate(p.last);
    if (lastDate == null) {
      return const PmInfo(
        status: 'none',
        displayText: 'Set a last done date',
      );
    }

    final next = addDays(lastDate, interval);
    final left = diffInDays(next, today);

    final status = left < 0
        ? 'overdue'
        : (left <= 7 ? 'soon' : 'ok');

    String text;
    if (left < 0) {
      final absLeft = -left;
      text = '$absLeft ${absLeft == 1 ? "day" : "days"} overdue';
    } else if (left == 0) {
      text = 'Due today';
    } else if (left <= 7) {
      text = 'Due in $left ${left == 1 ? "day" : "days"}';
    } else {
      text = 'Due ${formatDateDisplay(formatDateIso(next))}';
    }

    return PmInfo(
      status: status,
      nextDate: next,
      daysLeft: left,
      displayText: text,
    );
  }

  String partInfo(Part k) {
    return k.isReorder ? 'reorder' : 'ok';
  }

  DerivedData derive([int? days]) {
    final dDays = days ?? _settings.periodDays;
    final t = today;
    final startIso = formatDateIso(addDays(t, -dDays));
    final d90 = formatDateIso(addDays(t, -90));
    final d180 = formatDateIso(addDays(t, -180));

    final sched = _settings.hoursPerDay * dDays * _settings.daysPerWeek / 7.0;

    final mById = Map<String, Machine>.from(_machines);
    final stats = <String, MachineStats>{};
    for (final m in _machines.values) {
      stats[m.id] = MachineStats();
    }

    final sortedJobsList = _jobs.values.toList()
      ..sort((a, b) => b.no.compareTo(a.no));

    double totalCost = 0.0;
    double partsCost = 0.0;
    double labourCost = 0.0;
    int repeat = 0;
    int jobsIn = 0;
    int planned = 0;
    int noCat = 0;
    final byCat = <String, CategoryBreakdown>{};
    final byTech = <String, TechStats>{};
    final patternsMap = <String, FailurePattern>{};

    for (final j in sortedJobsList) {
      final st = stats[j.machine];
      if (j.status != 'Completed' && st != null) {
        st.open++;
      }

      final isBreakdown = AppConstants.breakdownTypes.contains(j.type);

      if (st != null) {
        st.lifeCost += j.totalCost;
        st.lifeDown += j.downtime;
        if (isBreakdown) {
          st.lifeBr++;
          if (j.date.compareTo(d90) >= 0) {
            st.br90++;
          } else if (j.date.compareTo(d180) >= 0) {
            st.brPrev++;
          }
        }
      }

      if (j.date.compareTo(startIso) >= 0) {
        jobsIn++;
        totalCost += j.totalCost;
        partsCost += j.partsCost;
        labourCost += j.labourCost;
        if (j.repeat) repeat++;
        if (AppConstants.plannedTypes.contains(j.type)) planned++;

        if (st != null) {
          st.jobs++;
          st.down += j.downtime;
          st.cost += j.totalCost;
          if (isBreakdown) {
            st.br++;
            st.bdown += j.downtime;
            final causeTrimmed = j.cause.trim();
            if (causeTrimmed.isNotEmpty && causeTrimmed != '-') {
              st.causes[causeTrimmed] = (st.causes[causeTrimmed] ?? 0) + 1;
            }
          }
        }

        if (isBreakdown) {
          final ct = j.cat.trim();
          if (ct.isEmpty || ct == 'Unknown') {
            noCat++;
          }
          final key = ct.isNotEmpty ? ct : 'Not recorded';
          final cb = byCat.putIfAbsent(key, () => CategoryBreakdown());
          cb.count++;
          cb.hours += j.downtime;
        }

        if (j.tech.trim().isNotEmpty) {
          final techKey = j.tech.trim();
          final tt = byTech.putIfAbsent(techKey, () => TechStats());
          tt.totalJobs++;
          if (j.status == 'Completed') {
            tt.completedJobs++;
            if (jobFlag(j) == 'late') {
              tt.lateJobs++;
            }
          }
          tt.downtimeHours += j.downtime;
        }
      }

      if (isBreakdown &&
          j.date.compareTo(d180) >= 0 &&
          j.cat.isNotEmpty &&
          j.cat != 'Unknown' &&
          j.cat != 'Other' &&
          st != null) {
        final k = '${j.machine}|${j.cat}';
        final pat = patternsMap.putIfAbsent(
            k,
            () => FailurePattern(
                  machineId: j.machine,
                  category: j.cat,
                ));
        pat.count++;
        pat.downtimeHours += j.downtime;
        pat.cost += j.totalCost;
        pat.jobs.add(j);
      }
    }

    final patterns = patternsMap.values.where((p) => p.count >= 2).toList()
      ..sort((a, b) => b.downtimeHours.compareTo(a.downtimeHours));

    final pmsWithInfo = _pmTasks.values.map((p) {
      final info = pmInfo(p);
      final st = stats[p.machine];
      if (info.status == 'overdue' && st != null) {
        st.pmOver++;
      }
      return PmTaskWithInfo(task: p, info: info);
    }).toList();

    final mCount = _machines.length;
    double tDown = 0.0;
    int tBr = 0;
    double tBd = 0.0;

    for (final m in _machines.values) {
      final st = stats[m.id]!;
      tDown += st.down;
      tBr += st.br;
      tBd += st.bdown;

      st.mttr = st.br > 0 ? st.bdown / st.br : 0.0;
      st.mtbf = st.br > 0 ? (sched - st.down) / st.br : null;
      st.avail = sched > 0 ? (sched - st.down) / sched : null;

      final rc = m.replaceCost > 0 ? m.replaceCost : m.purchaseCost;
      st.replaceCost = rc;
      st.loss = st.lifeDown * _settings.lossPerHour;
      st.tco = st.lifeCost + st.loss;
      st.ratio = rc > 0 ? st.tco / rc : null;
      st.verdict = st.ratio == null
          ? 'unknown'
          : (st.ratio! >= 0.5
              ? 'review'
              : (st.ratio! >= 0.3 ? 'watch' : 'ok'));
      st.rising = st.br90 >= 2 && st.br90 > st.brPrev;

      double? age;
      if (m.purchaseDate.isNotEmpty) {
        final pDate = parseDate(m.purchaseDate);
        if (pDate != null) {
          age = diffInDays(t, pDate) / 365.25;
        }
      } else if (m.year.isNotEmpty) {
        final y = int.tryParse(m.year);
        if (y != null) {
          age = (t.year - y).toDouble();
        }
      }
      st.age = age;
      st.lifeUsed = (age != null && m.lifeYears > 0) ? age / m.lifeYears : null;
    }

    final plantAvail = (mCount > 0 && sched > 0)
        ? (mCount * sched - tDown) / (mCount * sched)
        : null;
    final plantMtbf = tBr > 0 ? (mCount * sched - tDown) / tBr : null;
    final plantMttr = tBr > 0 ? tBd / tBr : null;

    final overdueJobs = sortedJobsList.where((j) => jobFlag(j) == 'overdue').toList();
    final openJobs = sortedJobsList.where((j) => j.status != 'Completed').toList();
    final urgentOpen = openJobs.where((j) => j.priority == 'Urgent').toList();
    final reorder = _parts.values.where((k) => k.isReorder).toList();
    final pmOver = pmsWithInfo.where((p) => p.info.status == 'overdue').toList();
    final pmSoon = pmsWithInfo.where((p) => p.info.status == 'soon').toList();
    final pmTotal = pmsWithInfo.where((p) => p.info.status != 'none').length;
    final pmCompliance = pmTotal > 0 ? (pmTotal - pmOver.length) / pmTotal : null;

    int oldestDays = 0;
    for (final j in openJobs) {
      final pDate = parseDate(j.date);
      if (pDate != null) {
        final d = diffInDays(t, pDate);
        if (d > oldestDays) oldestDays = d;
      }
    }

    return DerivedData(
      settings: _settings,
      periodDays: dDays,
      startIsoDate: startIso,
      scheduledHoursPerMachine: sched,
      machineById: mById,
      statsByMachineId: stats,
      sortedJobs: sortedJobsList,
      pmsWithInfo: pmsWithInfo,
      totalMachines: mCount,
      totalDowntime: tDown,
      totalBreakdowns: tBr,
      plantAvailability: plantAvail,
      plantMttr: plantMttr,
      plantMtbf: plantMtbf,
      overdueJobs: overdueJobs,
      openJobs: openJobs,
      urgentOpenJobs: urgentOpen,
      partsToReorder: reorder,
      overduePms: pmOver,
      soonPms: pmSoon,
      pmCompliance: pmCompliance,
      totalCost: totalCost,
      partsCost: partsCost,
      labourCost: labourCost,
      repeatFaults: repeat,
      jobsInPeriod: jobsIn,
      plannedJobsInPeriod: planned,
      breakdownsWithoutCategory: noCat,
      byCategory: byCat,
      byTechnician: byTech,
      patterns: patterns,
      oldestOpenJobDays: oldestDays,
      totalProductionLoss: tDown * _settings.lossPerHour,
    );
  }

  int jobScore(Job j, DerivedData d) {
    final open = j.status != 'Completed';
    final m = d.machineById[j.machine];
    final base = open ? 0 : 1000000;
    final f = jobFlag(j);
    final flagScore = f == 'overdue' ? 0 : 100;
    final prioIndex = AppConstants.priorities.indexOf(j.priority);
    final pScore = (prioIndex >= 0 ? prioIndex : 2) * 10;
    final critIndex = m != null ? AppConstants.criticalities.indexOf(m.crit) : 2;
    final cScore = (critIndex >= 0 ? critIndex : 2) * 3;
    return base + flagScore + pScore + cScore;
  }

  List<AttentionItem> attention([DerivedData? d]) {
    d ??= derive();
    final items = <AttentionItem>[];

    for (final j in d.openJobs) {
      final f = jobFlag(j);
      final m = d.machineById[j.machine];
      final cA = (m != null && m.crit == 'A') ? 0.5 : 0.0;
      if (f == 'overdue' || j.priority == 'Urgent') {
        final base = f == 'overdue' ? 3.0 : 2.0;
        items.add(AttentionItem(
          severity: base + cA,
          kind: 'job',
          target: j,
        ));
      }
    }

    for (final p in d.overduePms) {
      final m = d.machineById[p.task.machine];
      final cA = (m != null && m.crit == 'A') ? 0.5 : 0.0;
      items.add(AttentionItem(
        severity: 3.0 + cA,
        kind: 'pm',
        target: p,
      ));
    }

    for (final p in d.pmsWithInfo) {
      if (p.info.status == 'soon' && (p.info.daysLeft ?? 999) <= 3) {
        items.add(AttentionItem(
          severity: 1.5,
          kind: 'pm',
          target: p,
        ));
      }
    }

    for (final k in d.partsToReorder) {
      items.add(AttentionItem(
        severity: k.critical ? 2.0 : 1.0,
        kind: 'part',
        target: k,
      ));
    }

    items.sort((a, b) => b.severity.compareTo(a.severity));
    return items;
  }

  List<AttentionItem> reminders(Machine m, [DerivedData? d]) {
    d ??= derive();
    final rem = <AttentionItem>[];

    for (final p in d.pmsWithInfo) {
      if (p.task.machine == m.id &&
          (p.info.status == 'overdue' || p.info.status == 'soon')) {
        rem.add(AttentionItem(
          severity: p.info.status == 'overdue' ? 3.0 : 2.0,
          kind: 'pm',
          target: p,
        ));
      }
    }

    for (final j in d.openJobs) {
      if (j.machine == m.id) {
        rem.add(AttentionItem(
          severity: jobFlag(j) == 'overdue' ? 3.0 : 1.0,
          kind: 'job',
          target: j,
        ));
      }
    }

    for (final k in _parts.values) {
      if (k.machine == m.id && k.isReorder) {
        rem.add(AttentionItem(
          severity: k.critical ? 2.0 : 1.0,
          kind: 'part',
          target: k,
        ));
      }
    }

    if (m.warrantyEnd.isNotEmpty) {
      final wDate = parseDate(m.warrantyEnd);
      if (wDate != null) {
        final wd = diffInDays(wDate, today);
        if (wd >= 0 && wd <= 60) {
          rem.add(AttentionItem(
            severity: 1.0,
            kind: 'text',
            text: 'Warranty ends in $wd ${wd == 1 ? "day" : "days"}. Report any fault before then.',
          ));
        }
      }
    }

    final st = d.statsByMachineId[m.id];
    if (st != null) {
      if (st.verdict == 'review' && st.ratio != null) {
        final pctStr = '${(st.ratio! * 100).round()}%';
        rem.add(AttentionItem(
          severity: 2.0,
          kind: 'text',
          text: 'Total maintenance cost is $pctStr of the replacement cost. Review repair or replace.',
        ));
      }
      if (st.rising) {
        rem.add(AttentionItem(
          severity: 2.0,
          kind: 'text',
          text: 'Breakdowns are rising: ${st.br90} in the last 90 days against ${st.brPrev} in the 90 days before.',
        ));
      }
    }

    rem.sort((a, b) => b.severity.compareTo(a.severity));
    return rem;
  }

  // --- CRUD OPERATIONS ---

  Future<void> putMachine(Machine m) async {
    _machines[m.id] = m;
    notifyListeners();
    await _persist();
  }

  Future<void> deleteMachine(String id) async {
    _machines.remove(id);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleMachineDoc(String machineId, String docKey) async {
    final m = _machines[machineId];
    if (m == null) return;
    final docs = Map<String, bool>.from(m.docs);
    docs[docKey] = !(docs[docKey] ?? false);
    _machines[machineId] = m.copyWith(docs: docs);
    notifyListeners();
    await _persist();
  }

  Future<void> putJob(Job j, {bool deductStock = false}) async {
    _jobs[j.id] = j;

    if (deductStock) {
      for (final u in j.partsUsed) {
        final part = _parts[u.id];
        if (part != null) {
          final newQty = max(0, part.qty - u.qty);
          _parts[u.id] = part.copyWith(qty: newQty);
        }
      }
    }

    notifyListeners();
    await _persist();
  }

  Future<void> deleteJob(String id) async {
    _jobs.remove(id);
    notifyListeners();
    await _persist();
  }

  Future<void> putPmTask(PmTask p) async {
    _pmTasks[p.id] = p;
    notifyListeners();
    await _persist();
  }

  Future<void> deletePmTask(String id) async {
    _pmTasks.remove(id);
    notifyListeners();
    await _persist();
  }

  Future<void> recordPmDone(
    String pmId, {
    required String date,
    String? tech,
    double downtime = 0.0,
    double labourCost = 0.0,
    String notes = '',
  }) async {
    final p = _pmTasks[pmId];
    if (p == null) return;

    final nextNo = _jobs.values.fold<int>(0, (m, x) => max(m, x.no)) + 1;
    final jobId = 'job_${DateTime.now().millisecondsSinceEpoch}';

    final job = Job(
      id: jobId,
      no: nextNo,
      date: date,
      machine: p.machine,
      type: 'Preventive',
      priority: 'Regular',
      desc: p.task,
      status: 'Completed',
      done: date,
      tech: tech ?? p.tech,
      downtime: downtime,
      labourCost: labourCost,
      notes: notes,
      stockApplied: true,
      pmId: p.id,
    );

    final updatedPm = p.copyWith(
      last: date,
      tech: (tech != null && tech.isNotEmpty) ? tech : p.tech,
    );

    _jobs[jobId] = job;
    _pmTasks[p.id] = updatedPm;
    notifyListeners();
    await _persist();
  }

  Future<void> putPart(Part p) async {
    _parts[p.id] = p;
    notifyListeners();
    await _persist();
  }

  Future<void> deletePart(String id) async {
    _parts.remove(id);
    notifyListeners();
    await _persist();
  }

  Future<void> updatePartQty(String id, int delta) async {
    final p = _parts[id];
    if (p == null) return;
    final newQty = max(0, p.qty + delta);
    _parts[id] = p.copyWith(qty: newQty);
    notifyListeners();
    await _persist();
  }

  Future<void> updateSettings(AppSettings s) async {
    _settings = s;
    notifyListeners();
    await _persist();
  }

  Future<void> loadSampleData() async {
    final sample = SampleDataGenerator.generateSampleData(_settings);
    _machines = Map<String, Machine>.from(sample['machines'] as Map);
    _jobs = Map<String, Job>.from(sample['jobs'] as Map);
    _pmTasks = Map<String, PmTask>.from(sample['pm'] as Map);
    _parts = Map<String, Part>.from(sample['parts'] as Map);
    final sm = sample['settings'] as Map;
    if (sm['main'] != null) {
      _settings = sm['main'] as AppSettings;
    }
    notifyListeners();
    await _persist();
  }

  Future<void> clearSampleData() async {
    _machines.removeWhere((k, v) => v.sample);
    _jobs.removeWhere((k, v) => v.sample);
    _pmTasks.removeWhere((k, v) => v.sample);
    _parts.removeWhere((k, v) => v.sample);
    notifyListeners();
    await _persist();
  }

  // --- REPORT EXPORTS & TEXTS ---

  String reorderText() {
    final d = derive();
    final lines = <String>[
      '${_settings.company} spare parts to reorder (${formatDateDisplay(formatDateIso(today))})\n'
    ];
    for (final k in d.partsToReorder) {
      final m = d.machineById[k.machine];
      final machPart = m != null ? ' (${m.name})' : '';
      final suppPart = k.supplier.isNotEmpty ? ', supplier ${k.supplier}' : '';
      final leadPart = (k.lead != null && k.lead! > 0) ? ', lead time ${k.lead} days' : '';
      final critPart = k.critical ? ' [critical]' : '';
      lines.add('- ${k.name}$machPart: ${k.qty} in stock, minimum ${k.min}$suppPart$leadPart$critPart');
    }
    return lines.join('\n');
  }

  List<String> reportSummaryLines([int? days]) {
    final d = derive(days);
    final period = days ?? _settings.periodDays;
    final lines = <String>[];

    final availStr = d.plantAvailability != null
        ? ' (plant availability ${(d.plantAvailability! * 100).toStringAsFixed(1)}%).'
        : '.';
    lines.add(
      'In the last $period days the plant recorded ${d.jobsInPeriod} ${d.jobsInPeriod == 1 ? "job" : "jobs"}, '
      '${d.totalBreakdowns} of them breakdowns, with ${d.totalDowntime.toStringAsFixed(1)} hours of downtime$availStr',
    );

    final machinesWithStats = _machines.values.map((m) => MapEntry(m, d.statsByMachineId[m.id]!)).toList()
      ..sort((a, b) => b.value.down.compareTo(a.value.down));

    if (machinesWithStats.isNotEmpty && machinesWithStats.first.value.down > 0) {
      final top = machinesWithStats.first;
      final share = d.totalDowntime > 0 ? (top.value.down / d.totalDowntime * 100).round() : 0;
      final sortedCauses = top.value.causes.keys.toList()
        ..sort((a, b) => top.value.causes[b]!.compareTo(top.value.causes[a]!));
      final causeStr = sortedCauses.isNotEmpty ? '. Recorded causes: ${sortedCauses.take(3).join("; ")}.' : '.';
      lines.add(
        '${top.key.name} caused $share% of all downtime (${top.value.down.toStringAsFixed(1)} hours, '
        '${top.value.br} ${top.value.br == 1 ? "breakdown" : "breakdowns"})$causeStr',
      );
    }

    if (_settings.lossPerHour > 0 && d.totalDowntime > 0) {
      lines.add(
        'Estimated production lost to downtime: ${_settings.currency} ${d.totalProductionLoss.round()} '
        'at ${_settings.lossPerHour.round()} per hour.',
      );
    }

    if (d.patterns.isNotEmpty) {
      final p = d.patterns.first;
      final pm = d.machineById[p.machineId];
      final mName = pm != null ? pm.name : 'A machine';
      final advice = AppConstants.failureAdvice[p.category] ?? '';
      lines.add(
        'Failure pattern: $mName failed from "${p.category.toLowerCase()}" ${p.count} times in 180 days '
        '(${p.downtimeHours.toStringAsFixed(1)} hours lost). $advice',
      );
    }

    if (d.repeatFaults > 0) {
      lines.add(
        '${d.repeatFaults} repeat ${d.repeatFaults == 1 ? "fault" : "faults"} recorded. '
        'A repeat fault means the first repair did not remove the root cause.',
      );
    }

    if (d.pmCompliance != null) {
      final compPct = '${(d.pmCompliance! * 100).round()}%';
      final planShare = d.jobsInPeriod > 0 ? '${(d.plannedJobsInPeriod / d.jobsInPeriod * 100).round()}%' : '0%';
      lines.add(
        'Preventive maintenance: $compPct of planned tasks are up to date; ${d.overduePms.length} '
        '${d.overduePms.length == 1 ? "task" : "tasks"} overdue. Planned work was $planShare of all jobs.',
      );
    } else {
      lines.add('No preventive maintenance plan is recorded yet.');
    }

    final critParts = d.partsToReorder.where((k) => k.critical).toList();
    if (d.partsToReorder.isNotEmpty) {
      final critStr = critParts.isNotEmpty ? ', including critical: ${critParts.map((k) => k.name).join(", ")}.' : '.';
      lines.add('${d.partsToReorder.length} spare ${d.partsToReorder.length == 1 ? "part" : "parts"} at or below minimum stock$critStr');
    } else {
      lines.add('All listed spare parts are above minimum stock.');
    }

    if (d.totalCost > 0) {
      lines.add(
        'Maintenance cost in the period: ${_settings.currency} ${d.totalCost.round()} '
        '(parts ${d.partsCost.round()}, labour ${d.labourCost.round()}).',
      );
    }

    final rv = _machines.values.where((m) => d.statsByMachineId[m.id]?.verdict == 'review').toList();
    if (rv.isNotEmpty) {
      lines.add(
        'Repair or replace review: ${rv.map((m) => m.name).join(", ")}. '
        'Total maintenance and downtime cost is above half of the replacement cost.',
      );
    }

    return lines;
  }

  String reportText([int? days]) {
    final d = derive(days);
    final header = '${_settings.company} maintenance summary '
        '(${formatDateDisplay(d.startIsoDate)} to ${formatDateDisplay(formatDateIso(today))})\n\n';
    return header + reportSummaryLines(days).join('\n\n');
  }

  String exportJobsCsv() {
    final d = derive();
    final rows = <List<String>>[
      [
        'Work order',
        'Date raised',
        'Machine',
        'Type',
        'Priority',
        'Problem',
        'Symptom',
        'Cause category',
        'Root cause',
        'What was done',
        'Repeat fault',
        'Technician',
        'Scheduled',
        'Status',
        'Completed',
        'Downtime hours',
        'Parts cost',
        'Labour cost',
        'Total cost',
      ]
    ];

    final sorted = d.sortedJobs.reversed.toList();
    for (final j in sorted) {
      final m = d.machineById[j.machine];
      rows.add([
        j.workOrderNo,
        j.date,
        m != null ? m.name : '',
        j.type,
        j.priority,
        j.desc,
        j.sym,
        j.cat,
        j.cause,
        j.rem,
        j.repeat ? 'Yes' : 'No',
        j.tech,
        j.sched,
        j.status,
        j.done,
        j.downtime.toString(),
        j.partsCost.toString(),
        j.labourCost.toString(),
        j.totalCost.toString(),
      ]);
    }

    return rows.map((r) => r.map(_csvEscape).join(',')).join('\n');
  }

  String _csvEscape(String v) {
    if (v.contains(',') || v.contains('"') || v.contains('\n')) {
      return '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }
}
