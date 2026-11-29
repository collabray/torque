import 'package:flutter_test/flutter_test.dart';
import 'package:torque/constants/app_constants.dart';
import 'package:torque/models/app_settings.dart';
import 'package:torque/models/job.dart';
import 'package:torque/models/machine.dart';
import 'package:torque/models/part.dart';
import 'package:torque/models/pm_task.dart';
import 'package:torque/services/sample_data.dart';
import 'package:torque/state/app_state.dart';

void main() {
  group('Data Models Tests', () {
    test('Machine serialization', () {
      final m = Machine(
        id: 'm1',
        code: 'E01',
        name: 'Heidelberg Speedmaster',
        category: 'Printing',
        crit: 'A',
        purchaseCost: 5000000,
        replaceCost: 6500000,
        docs: const {'manual': true, 'elec': true},
      );

      final json = m.toJson();
      final fromJson = Machine.fromJson(json, 'm1');

      expect(fromJson.id, 'm1');
      expect(fromJson.code, 'E01');
      expect(fromJson.name, 'Heidelberg Speedmaster');
      expect(fromJson.documentsCount, 2);
      expect(fromJson.purchaseCost, 5000000);
    });

    test('Job serialization and work order format', () {
      final j = Job(
        id: 'j1',
        no: 7,
        date: '2026-11-01',
        machine: 'm1',
        desc: 'Drive belt replacement',
        priority: 'High',
        downtime: 3.5,
        partsOther: 500,
        partsCost: 2000,
        labourCost: 1500,
      );

      expect(j.workOrderNo, 'WO-0007');
      expect(j.totalCost, 3500);

      final json = j.toJson();
      final fromJson = Job.fromJson(json, 'j1');

      expect(fromJson.workOrderNo, 'WO-0007');
      expect(fromJson.downtime, 3.5);
      expect(fromJson.totalCost, 3500);
    });

    test('Part reorder check', () {
      const p1 = Part(id: 'p1', name: 'Suction cup', qty: 2, min: 4);
      const p2 = Part(id: 'p2', name: 'Blade', qty: 5, min: 2);

      expect(p1.isReorder, isTrue);
      expect(p2.isReorder, isFalse);
    });
  });

  group('Formulas & Derived Stats Tests', () {
    late AppState state;

    setUp(() {
      state = AppState();
    });

    test('Job due date and target days calculation', () {
      final jUrgent = Job(
        id: 'j1',
        no: 1,
        date: '2026-11-10',
        machine: 'm1',
        desc: 'Urgent repair',
        priority: 'Urgent',
      );
      final jRegular = Job(
        id: 'j2',
        no: 2,
        date: '2026-11-10',
        machine: 'm1',
        desc: 'Regular repair',
        priority: 'Regular',
      );

      final dueUrgent = state.jobDue(jUrgent);
      final dueRegular = state.jobDue(jRegular);

      expect(state.formatDateIso(dueUrgent), '2026-11-11'); // +1 day
      expect(state.formatDateIso(dueRegular), '2026-11-17'); // +7 days
    });

    test('PM interval and status calculation', () {
      const pmWeekly = PmTask(
        id: 'pm1',
        machine: 'm1',
        task: 'Grease bearings',
        freq: 'Weekly',
        last: '2026-11-01',
      );

      final info = state.pmInfo(pmWeekly);
      expect(info.status, isNotNull);
      expect(info.displayText, contains('overdue'));
    });

    test('Sample data generator produces valid plant data', () {
      const settings = AppSettings(company: 'Test Plant');
      final sample = SampleDataGenerator.generateSampleData(settings);

      final machines = sample['machines'] as Map<String, Machine>;
      final jobs = sample['jobs'] as Map<String, Job>;
      final parts = sample['parts'] as Map<String, Part>;
      final pm = sample['pm'] as Map<String, PmTask>;

      expect(machines.length, 7);
      expect(jobs.length, 18);
      expect(parts.length, 9);
      expect(pm.length, 12);

      expect(machines.containsKey('sm1'), isTrue);
      expect(machines['sm1']!.name, contains('Offset press'));
    });

    test('Constants definitions verification', () {
      expect(AppConstants.priorities, containsAll(['Urgent', 'High', 'Regular', 'Low']));
      expect(AppConstants.breakdownTypes, containsAll(['Repair', 'Replacement']));
      expect(AppConstants.criticalities, containsAll(['A', 'B', 'C']));
    });
  });
}
