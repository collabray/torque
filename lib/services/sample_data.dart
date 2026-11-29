import 'package:intl/intl.dart';
import '../models/app_settings.dart';
import '../models/job.dart';
import '../models/machine.dart';
import '../models/part.dart';
import '../models/pm_task.dart';

class SampleDataGenerator {
  static String _isoDate(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static String _ago(int days) {
    return _isoDate(_today().subtract(Duration(days: days)));
  }

  static Map<String, dynamic> generateSampleData(AppSettings currentSettings) {
    const fa = 'Freelancer A';
    const fb = 'Freelancer B';
    const fc = 'Freelancer C';
    const me = 'Maintenance engineer';

    final machines = <String, Machine>{
      'sm1': Machine(
        id: 'sm1',
        code: 'E01',
        name: 'Offset press, 4-colour',
        category: 'Printing',
        make: 'Sample Press Makers',
        model: 'SP-74',
        serial: 'SN-1001',
        year: '2012',
        location: 'Press hall',
        crit: 'A',
        status: 'Running',
        power: '45 kW',
        purchaseDate: _ago(2700),
        purchaseCost: 4500000,
        replaceCost: 6500000,
        lifeYears: 20,
        warrantyEnd: '',
        supplier: 'Sample Spares Ltd',
        supplierContact: '0711 000 000',
        notes: 'Main production machine.',
        docs: const {'manual': true, 'elec': true, 'parts': true, 'lube': false},
        docNote: 'Manuals in the office cabinet, shelf 2',
        sample: true,
      ),
      'sm2': Machine(
        id: 'sm2',
        code: 'E02',
        name: 'Perfect binder',
        category: 'Binding and finishing',
        make: 'Sample Bindery Co',
        model: 'PUR-270',
        serial: 'SN-2044',
        year: '2020',
        location: 'Finishing',
        crit: 'A',
        status: 'Under repair',
        power: '12 kW',
        purchaseDate: _ago(1600),
        purchaseCost: 2800000,
        replaceCost: 3500000,
        lifeYears: 15,
        warrantyEnd: _ago(-40),
        supplier: 'Sample Spares Ltd',
        supplierContact: '0711 000 000',
        notes: 'Hydraulic clamp. Check seals every month.',
        docs: const {'manual': true, 'elec': false, 'parts': true, 'lube': false},
        docNote: 'Manual with the supplier',
        sample: true,
      ),
      'sm3': Machine(
        id: 'sm3',
        code: 'E03',
        name: 'Guillotine cutter',
        category: 'Cutting',
        make: 'Sample Cutters',
        model: 'GC-115',
        serial: 'SN-3310',
        year: '2018',
        location: 'Finishing',
        crit: 'B',
        status: 'Running',
        power: '7.5 kW',
        purchaseDate: _ago(2100),
        purchaseCost: 1200000,
        replaceCost: 1500000,
        lifeYears: 20,
        warrantyEnd: '',
        supplier: 'Sample Spares Ltd',
        supplierContact: '0711 000 000',
        notes: '',
        docs: const {'manual': true, 'elec': true, 'parts': true, 'lube': true},
        docNote: 'Red folder, office',
        sample: true,
      ),
      'sm4': Machine(
        id: 'sm4',
        code: 'E04',
        name: 'Folding machine',
        category: 'Folding',
        make: 'Sample Folders',
        model: 'T52',
        serial: 'SN-4120',
        year: '2017',
        location: 'Finishing',
        crit: 'B',
        status: 'Running',
        power: '3 kW',
        purchaseDate: _ago(3300),
        purchaseCost: 600000,
        replaceCost: 450000,
        lifeYears: 12,
        warrantyEnd: '',
        supplier: '',
        supplierContact: '',
        notes: 'Old machine with a history of drive problems.',
        docs: const {'manual': false, 'elec': false, 'parts': false, 'lube': false},
        docNote: '',
        sample: true,
      ),
      'sm5': Machine(
        id: 'sm5',
        code: 'E05',
        name: 'Air compressor',
        category: 'Compressed air',
        make: 'Sample Air Systems',
        model: 'RS-22',
        serial: 'SN-5502',
        year: '2021',
        location: 'Utility room',
        crit: 'A',
        status: 'Running',
        power: '22 kW',
        purchaseDate: _ago(1300),
        purchaseCost: 650000,
        replaceCost: 800000,
        lifeYears: 15,
        warrantyEnd: _ago(-20),
        supplier: 'Sample Pneumatics Kenya',
        supplierContact: '0722 000 000',
        notes: '',
        docs: const {'manual': true, 'elec': true, 'parts': true, 'lube': true},
        docNote: 'Utility room cabinet',
        sample: true,
      ),
      'sm6': Machine(
        id: 'sm6',
        code: 'E06',
        name: 'Laminator',
        category: 'Binding and finishing',
        make: 'Sample Thermal',
        model: 'TL-52',
        serial: 'SN-6078',
        year: '2022',
        location: 'Finishing',
        crit: 'B',
        status: 'Running',
        power: '6 kW',
        purchaseDate: _ago(1000),
        purchaseCost: 700000,
        replaceCost: 850000,
        lifeYears: 12,
        warrantyEnd: '',
        supplier: 'Sample Electrical Supplies',
        supplierContact: '0733 000 000',
        notes: '',
        docs: const {'manual': true, 'elec': true, 'parts': false, 'lube': false},
        docNote: '',
        sample: true,
      ),
      'sm7': Machine(
        id: 'sm7',
        code: 'E07',
        name: 'Wire stitcher',
        category: 'Binding and finishing',
        make: 'Sample Stitch',
        model: 'S4',
        serial: 'SN-7015',
        year: '2016',
        location: 'Finishing',
        crit: 'C',
        status: 'Running',
        power: '1.5 kW',
        purchaseDate: _ago(3600),
        purchaseCost: 350000,
        replaceCost: 150000,
        lifeYears: 10,
        warrantyEnd: '',
        supplier: '',
        supplierContact: '',
        notes: '',
        docs: const {'manual': false, 'elec': false, 'parts': true, 'lube': false},
        docNote: '',
        sample: true,
      ),
    };

    final partsRaw = [
      ['sk01', 'Feeder suction cups', 'sm1', true, 2, 4, 14, 'Sample Spares Ltd', 600.0, 'A1-1'],
      ['sk02', 'Cutting blade', 'sm3', true, 2, 1, 21, 'Sample Spares Ltd', 9500.0, 'A1-2'],
      ['sk03', 'Glue pot thermostat', 'sm2', true, 2, 1, 10, 'Sample Electrical Supplies', 3200.0, 'B2-1'],
      ['sk04', 'Air filter element', 'sm5', false, 3, 2, 7, 'Sample Pneumatics Kenya', 1800.0, 'B1-4'],
      ['sk05', 'Hydraulic seal kit', 'sm2', true, 0, 1, 14, 'Sample Spares Ltd', 2400.0, 'B2-2'],
      ['sk06', 'Folder belt set', 'sm4', false, 4, 2, 7, 'Sample Spares Ltd', 1500.0, 'A2-3'],
      ['sk07', 'Staple former', 'sm7', false, 5, 3, 5, 'Sample Spares Ltd', 350.0, 'A2-4'],
      ['sk08', 'Compressor oil 20 L', 'sm5', false, 2, 1, 3, 'Sample Pneumatics Kenya', 7800.0, 'C1-1'],
      ['sk09', 'Temperature controller', 'sm6', true, 2, 1, 12, 'Sample Electrical Supplies', 5600.0, 'B3-1'],
    ];

    final parts = <String, Part>{};
    final partNames = <String, String>{};
    final partCosts = <String, double>{};

    for (final p in partsRaw) {
      final id = p[0] as String;
      final name = p[1] as String;
      final cost = (p[8] as num).toDouble();
      partNames[id] = name;
      partCosts[id] = cost;
      parts[id] = Part(
        id: id,
        name: name,
        machine: p[2] as String,
        critical: p[3] as bool,
        qty: p[4] as int,
        min: p[5] as int,
        lead: p[6] as int,
        supplier: p[7] as String,
        cost: cost,
        loc: p[9] as String,
        sample: true,
      );
    }

    final jobsRaw = [
      [150, 'sm1', 'Repair', 'Urgent', 'Delivery gripper bar bent after sheet jam', 'Jam or misfeed', 'Debris or contamination', 'Foreign object in gripper mechanism', 'Replaced part', false, fa, 149, 'Completed', 149, 6.0, 12000.0, 2500.0, []],
      [80, 'sm3', 'Repair', 'High', 'Uneven cuts on guillotine', 'Poor output quality', 'Wear and age', 'Worn cutting blade', 'Replaced part', false, fa, 78, 'Completed', 78, 6.0, 0.0, 2500.0, [['sk02', 1]]],
      [74, 'sm1', 'Repair', 'Urgent', 'Paper misfeed, press stopped', 'Jam or misfeed', 'Wear and age', 'Worn feeder suction cups', 'Replaced part', false, fa, 74, 'Completed', 74, 4.0, 0.0, 2000.0, [['sk01', 4]]],
      [70, 'sm5', 'Service', 'Regular', 'Quarterly compressor service', '', '', 'Planned service', 'Lubricated', false, fc, 69, 'Completed', 69, 1.0, 0.0, 3000.0, [['sk04', 1], ['sk08', 1]]],
      [63, 'sm2', 'Repair', 'High', 'Glue not sticking', 'Poor output quality', 'Electrical fault', 'Faulty glue pot thermostat', 'Replaced part', false, fb, 61, 'Completed', 61, 8.0, 0.0, 3500.0, [['sk03', 1]]],
      [55, 'sm1', 'Repair', 'Urgent', 'Paper misfeed again', 'Jam or misfeed', 'Wear and age', 'Cups lasting only three weeks; wrong cup type fitted', 'Replaced part', true, fa, 55, 'Completed', 54, 5.0, 0.0, 2000.0, [['sk01', 4]]],
      [48, 'sm4', 'Inspection', 'Low', 'Monthly folder inspection', '', '', 'Planned inspection', '', false, me, 47, 'Completed', 47, 0.0, 0.0, 800.0, []],
      [41, 'sm2', 'Repair', 'Regular', 'Pages falling out after binding', 'Poor output quality', 'Wear and age', 'Dull spine milling cutter', 'Replaced part', false, fa, 38, 'Completed', 37, 3.0, 3800.0, 2200.0, []],
      [33, 'sm6', 'Repair', 'High', 'Laminator rollers overheating', 'Overheating', 'Sensor or control fault', 'Faulty temperature controller', 'Replaced part', false, fb, 31, 'Completed', 30, 7.0, 0.0, 3000.0, [['sk09', 1]]],
      [27, 'sm5', 'Repair', 'Urgent', 'Compressor not building pressure', 'Low pressure or power', 'Wear and age', 'Leaking unloader valve', 'Replaced part', false, fc, 26, 'Completed', 26, 9.0, 8900.0, 3500.0, []],
      [22, 'sm3', 'Replacement', 'Regular', 'Replace clamp pressure switch', 'Stops during run', 'Wear and age', 'Worn switch contacts', 'Replaced part', false, fb, 20, 'Completed', 20, 2.0, 2100.0, 1200.0, []],
      [15, 'sm1', 'Service', 'Regular', 'Press lubrication and cleaning service', '', '', 'Planned service', 'Lubricated', false, fa, 14, 'Completed', 14, 1.0, 1500.0, 2500.0, []],
      [10, 'sm7', 'Repair', 'High', 'Stitcher head jamming', 'Jam or misfeed', 'Wear and age', 'Bent staple former', 'Replaced part', false, fa, 8, 'Completed', 8, 3.0, 1100.0, 1500.0, [['sk07', 2]]],
      [12, 'sm4', 'Repair', 'Regular', 'Cutter safety guard loose', 'Other', 'Poor installation', 'To be diagnosed', '', false, '', null, 'Pending', null, 0.0, 0.0, 0.0, []],
      [6, 'sm2', 'Repair', 'Urgent', 'Binder clamp not closing', 'Leak', 'Wear and age', 'Hydraulic oil leak at clamp cylinder seal', '', true, fc, 5, 'In process', null, 4.0, 3200.0, 0.0, []],
      [4, 'sm6', 'Inspection', 'Regular', 'Check laminator thermostat after repair', '', '', 'Follow-up inspection', '', false, me, -2, 'Scheduled', null, 0.0, 0.0, 0.0, []],
      [3, 'sm1', 'Preventive', 'High', 'Replace worn feeder components', '', 'Wear and age', 'Prevent repeat suction cup failure', '', false, fa, -4, 'Scheduled', null, 0.0, 0.0, 0.0, []],
      [2, 'sm5', 'Inspection', 'Low', 'Check compressor oil level', '', '', 'Planned inspection', '', false, '', null, 'Pending', null, 0.0, 0.0, 0.0, []],
    ];

    jobsRaw.sort((a, b) => (b[0] as int).compareTo(a[0] as int));

    final jobs = <String, Job>{};
    for (int i = 0; i < jobsRaw.length; i++) {
      final r = jobsRaw[i];
      final rawParts = r[17] as List;
      final used = <JobPartUsed>[];
      double rc = 0.0;
      for (final u in rawParts) {
        final pid = u[0] as String;
        final q = u[1] as int;
        final c = partCosts[pid] ?? 0.0;
        rc += q * c;
        used.add(JobPartUsed(
          id: pid,
          name: partNames[pid] ?? pid,
          qty: q,
          cost: c,
        ));
      }

      final partsOther = (r[15] as num).toDouble();
      final schedDay = r[11] as int?;
      final doneDay = r[13] as int?;

      final jobId = 'sj${(i + 1).toString().padLeft(2, '0')}';
      jobs[jobId] = Job(
        id: jobId,
        no: i + 1,
        date: _ago(r[0] as int),
        machine: r[1] as String,
        type: r[2] as String,
        priority: r[3] as String,
        desc: r[4] as String,
        sym: r[5] as String,
        cat: r[6] as String,
        cause: r[7] as String,
        rem: r[8] as String,
        repeat: r[9] as bool,
        tech: r[10] as String,
        sched: schedDay == null ? '' : _ago(schedDay),
        status: r[12] as String,
        done: doneDay == null ? '' : _ago(doneDay),
        downtime: (r[14] as num).toDouble(),
        partsUsed: used,
        partsOther: partsOther,
        partsCost: rc + partsOther,
        labourCost: (r[16] as num).toDouble(),
        notes: '',
        stockApplied: true,
        sample: true,
      );
    }

    final pmRaw = [
      ['sm1', 'Lubricate chains and cylinders', 'Weekly', 5, fa, 'Grease all points on the lubrication chart. Wipe excess.'],
      ['sm1', 'Check feeder suction cups, replace if worn', 'Monthly', 20, fa, 'Check for cracks and hardening. Keep 4 spare cups in stock.'],
      ['sm1', 'Clean rollers and check dampening system', 'Weekly', 10, fa, ''],
      ['sm1', 'Inspect electrical panel for heat and loose terminals', 'Six-monthly', 100, fb, 'Use the thermal camera if available.'],
      ['sm2', 'Check glue pot temperature and clean', 'Weekly', 4, fb, 'Confirm set temperature against the display.'],
      ['sm2', 'Check hydraulic oil level and look for leaks', 'Monthly', 12, fc, 'Look closely at the clamp cylinder seal.'],
      ['sm3', 'Inspect blade, clamp and safety light curtain', 'Weekly', 9, me, ''],
      ['sm4', 'Check roller wear and belts', 'Monthly', 28, fa, ''],
      ['sm5', 'Drain condensate, check oil and air filter', 'Weekly', 3, fc, ''],
      ['sm5', 'Check safety valve and drive belts', 'Quarterly', 60, fc, ''],
      ['sm6', 'Clean rollers, check temperature controller', 'Monthly', 15, fb, ''],
      ['sm7', 'Lubricate and check staple head', 'Monthly', 33, fa, ''],
    ];

    final pm = <String, PmTask>{};
    for (int i = 0; i < pmRaw.length; i++) {
      final p = pmRaw[i];
      final pmId = 'sp${(i + 1).toString().padLeft(2, '0')}';
      pm[pmId] = PmTask(
        id: pmId,
        machine: p[0] as String,
        task: p[1] as String,
        freq: p[2] as String,
        last: _ago(p[3] as int),
        tech: p[4] as String,
        instructions: p[5] as String,
        sample: true,
      );
    }

    final existingTechs = currentSettings.techs.toList();
    for (final t in [fa, fb, fc, me]) {
      if (!existingTechs.contains(t)) {
        existingTechs.add(t);
      }
    }

    final newSettings = AppSettings(
      company: 'Sample Printing Co.',
      currency: 'KES',
      hoursPerDay: 8.0,
      daysPerWeek: 6.0,
      periodDays: 90,
      lossPerHour: 8000.0,
      techs: existingTechs,
      sample: true,
    );

    return {
      'machines': machines,
      'jobs': jobs,
      'pm': pm,
      'parts': parts,
      'settings': {'main': newSettings},
    };
  }
}
