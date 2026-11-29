class JobPartUsed {
  final String id;
  final String name;
  final int qty;
  final double cost;

  const JobPartUsed({
    required this.id,
    required this.name,
    required this.qty,
    required this.cost,
  });

  double get totalCost => qty * cost;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'qty': qty,
      'cost': cost,
    };
  }

  factory JobPartUsed.fromJson(Map<String, dynamic> json) {
    return JobPartUsed(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      qty: (json['qty'] as num?)?.toInt() ?? 1,
      cost: (json['cost'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Job {
  final String id;
  final int no;
  final String date; // YYYY-MM-DD
  final String machine; // machine ID
  final String type; // Repair, Replacement, Service, etc.
  final String priority; // Urgent, High, Regular, Low
  final String desc; // Problem or task
  final String sym; // Symptom
  final String cat; // Cause category
  final String cause; // Root cause
  final String rem; // Remedy
  final bool repeat;
  final String tech;
  final String sched; // YYYY-MM-DD
  final String status; // Pending, Scheduled, In process, On hold, Completed
  final String done; // YYYY-MM-DD
  final String notes;
  final double downtime; // hours
  final List<JobPartUsed> partsUsed;
  final double partsOther;
  final double partsCost;
  final double labourCost;
  final bool stockApplied;
  final String? pmId;
  final bool sample;

  const Job({
    required this.id,
    required this.no,
    required this.date,
    required this.machine,
    this.type = 'Repair',
    this.priority = 'Regular',
    required this.desc,
    this.sym = '',
    this.cat = '',
    this.cause = '',
    this.rem = '',
    this.repeat = false,
    this.tech = '',
    this.sched = '',
    this.status = 'Pending',
    this.done = '',
    this.notes = '',
    this.downtime = 0.0,
    this.partsUsed = const [],
    this.partsOther = 0.0,
    this.partsCost = 0.0,
    this.labourCost = 0.0,
    this.stockApplied = false,
    this.pmId,
    this.sample = false,
  });

  String get workOrderNo => 'WO-${no.toString().padLeft(4, '0')}';
  double get totalCost => partsCost + labourCost;

  Job copyWith({
    String? id,
    int? no,
    String? date,
    String? machine,
    String? type,
    String? priority,
    String? desc,
    String? sym,
    String? cat,
    String? cause,
    String? rem,
    bool? repeat,
    String? tech,
    String? sched,
    String? status,
    String? done,
    String? notes,
    double? downtime,
    List<JobPartUsed>? partsUsed,
    double? partsOther,
    double? partsCost,
    double? labourCost,
    bool? stockApplied,
    String? pmId,
    bool? sample,
  }) {
    return Job(
      id: id ?? this.id,
      no: no ?? this.no,
      date: date ?? this.date,
      machine: machine ?? this.machine,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      desc: desc ?? this.desc,
      sym: sym ?? this.sym,
      cat: cat ?? this.cat,
      cause: cause ?? this.cause,
      rem: rem ?? this.rem,
      repeat: repeat ?? this.repeat,
      tech: tech ?? this.tech,
      sched: sched ?? this.sched,
      status: status ?? this.status,
      done: done ?? this.done,
      notes: notes ?? this.notes,
      downtime: downtime ?? this.downtime,
      partsUsed: partsUsed ?? this.partsUsed,
      partsOther: partsOther ?? this.partsOther,
      partsCost: partsCost ?? this.partsCost,
      labourCost: labourCost ?? this.labourCost,
      stockApplied: stockApplied ?? this.stockApplied,
      pmId: pmId ?? this.pmId,
      sample: sample ?? this.sample,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'no': no,
      'date': date,
      'machine': machine,
      'type': type,
      'priority': priority,
      'desc': desc,
      'sym': sym,
      'cat': cat,
      'cause': cause,
      'rem': rem,
      'repeat': repeat,
      'tech': tech,
      'sched': sched,
      'status': status,
      'done': done,
      'notes': notes,
      'downtime': downtime,
      'partsUsed': partsUsed.map((p) => p.toJson()).toList(),
      'partsOther': partsOther,
      'partsCost': partsCost,
      'labourCost': labourCost,
      'stockApplied': stockApplied,
      'pmId': pmId,
      'sample': sample,
    };
  }

  factory Job.fromJson(Map<String, dynamic> json, String id) {
    List<JobPartUsed> used = [];
    if (json['partsUsed'] is List) {
      for (final item in json['partsUsed'] as List) {
        if (item is Map<String, dynamic>) {
          used.add(JobPartUsed.fromJson(item));
        } else if (item is Map) {
          used.add(JobPartUsed.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return Job(
      id: id,
      no: (json['no'] as num?)?.toInt() ?? 1,
      date: json['date']?.toString() ?? '',
      machine: json['machine']?.toString() ?? '',
      type: json['type']?.toString() ?? 'Repair',
      priority: json['priority']?.toString() ?? 'Regular',
      desc: json['desc']?.toString() ?? '',
      sym: json['sym']?.toString() ?? '',
      cat: json['cat']?.toString() ?? '',
      cause: json['cause']?.toString() ?? '',
      rem: json['rem']?.toString() ?? '',
      repeat: json['repeat'] == true,
      tech: json['tech']?.toString() ?? '',
      sched: json['sched']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      done: json['done']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      downtime: (json['downtime'] as num?)?.toDouble() ?? 0.0,
      partsUsed: used,
      partsOther: (json['partsOther'] as num?)?.toDouble() ?? 0.0,
      partsCost: (json['partsCost'] as num?)?.toDouble() ?? 0.0,
      labourCost: (json['labourCost'] as num?)?.toDouble() ?? 0.0,
      stockApplied: json['stockApplied'] == true,
      pmId: json['pmId']?.toString(),
      sample: json['sample'] == true,
    );
  }
}
