class AppSettings {
  final String company;
  final String currency;
  final double hoursPerDay;
  final double daysPerWeek;
  final int periodDays;
  final double lossPerHour;
  final List<String> techs;
  final bool sample;

  const AppSettings({
    this.company = 'My plant',
    this.currency = 'KES',
    this.hoursPerDay = 8.0,
    this.daysPerWeek = 6.0,
    this.periodDays = 30,
    this.lossPerHour = 0.0,
    this.techs = const [],
    this.sample = false,
  });

  AppSettings copyWith({
    String? company,
    String? currency,
    double? hoursPerDay,
    double? daysPerWeek,
    int? periodDays,
    double? lossPerHour,
    List<String>? techs,
    bool? sample,
  }) {
    return AppSettings(
      company: company ?? this.company,
      currency: currency ?? this.currency,
      hoursPerDay: hoursPerDay ?? this.hoursPerDay,
      daysPerWeek: daysPerWeek ?? this.daysPerWeek,
      periodDays: periodDays ?? this.periodDays,
      lossPerHour: lossPerHour ?? this.lossPerHour,
      techs: techs ?? this.techs,
      sample: sample ?? this.sample,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'company': company,
      'currency': currency,
      'hoursPerDay': hoursPerDay,
      'daysPerWeek': daysPerWeek,
      'periodDays': periodDays,
      'lossPerHour': lossPerHour,
      'techs': techs,
      'sample': sample,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      company: json['company'] as String? ?? 'My plant',
      currency: json['currency'] as String? ?? 'KES',
      hoursPerDay: (json['hoursPerDay'] as num?)?.toDouble() ?? 8.0,
      daysPerWeek: (json['daysPerWeek'] as num?)?.toDouble() ?? 6.0,
      periodDays: (json['periodDays'] as num?)?.toInt() ?? 30,
      lossPerHour: (json['lossPerHour'] as num?)?.toDouble() ?? 0.0,
      techs: (json['techs'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      sample: json['sample'] as bool? ?? false,
    );
  }
}
