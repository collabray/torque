class PmTask {
  final String id;
  final String machine; // machine ID
  final String task;
  final String freq; // Daily, Weekly, Monthly, Quarterly, Six-monthly, Yearly
  final String last; // YYYY-MM-DD
  final String tech;
  final String instructions;
  final bool sample;

  const PmTask({
    required this.id,
    required this.machine,
    required this.task,
    this.freq = 'Monthly',
    this.last = '',
    this.tech = '',
    this.instructions = '',
    this.sample = false,
  });

  PmTask copyWith({
    String? id,
    String? machine,
    String? task,
    String? freq,
    String? last,
    String? tech,
    String? instructions,
    bool? sample,
  }) {
    return PmTask(
      id: id ?? this.id,
      machine: machine ?? this.machine,
      task: task ?? this.task,
      freq: freq ?? this.freq,
      last: last ?? this.last,
      tech: tech ?? this.tech,
      instructions: instructions ?? this.instructions,
      sample: sample ?? this.sample,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'machine': machine,
      'task': task,
      'freq': freq,
      'last': last,
      'tech': tech,
      'instructions': instructions,
      'sample': sample,
    };
  }

  factory PmTask.fromJson(Map<String, dynamic> json, String id) {
    return PmTask(
      id: id,
      machine: json['machine']?.toString() ?? '',
      task: json['task']?.toString() ?? '',
      freq: json['freq']?.toString() ?? 'Monthly',
      last: json['last']?.toString() ?? '',
      tech: json['tech']?.toString() ?? '',
      instructions: json['instructions']?.toString() ?? '',
      sample: json['sample'] == true,
    );
  }
}
