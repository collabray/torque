class Part {
  final String id;
  final String name;
  final String machine; // machine ID or empty for any
  final bool critical;
  final int qty;
  final int min;
  final int? lead; // lead time in days
  final String supplier;
  final double cost; // unit cost
  final String loc; // shelf or location
  final bool sample;

  const Part({
    required this.id,
    required this.name,
    this.machine = '',
    this.critical = false,
    this.qty = 0,
    this.min = 0,
    this.lead,
    this.supplier = '',
    this.cost = 0.0,
    this.loc = '',
    this.sample = false,
  });

  bool get isReorder => qty <= min;

  Part copyWith({
    String? id,
    String? name,
    String? machine,
    bool? critical,
    int? qty,
    int? min,
    int? lead,
    String? supplier,
    double? cost,
    String? loc,
    bool? sample,
  }) {
    return Part(
      id: id ?? this.id,
      name: name ?? this.name,
      machine: machine ?? this.machine,
      critical: critical ?? this.critical,
      qty: qty ?? this.qty,
      min: min ?? this.min,
      lead: lead ?? this.lead,
      supplier: supplier ?? this.supplier,
      cost: cost ?? this.cost,
      loc: loc ?? this.loc,
      sample: sample ?? this.sample,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'machine': machine,
      'critical': critical,
      'qty': qty,
      'min': min,
      'lead': lead,
      'supplier': supplier,
      'cost': cost,
      'loc': loc,
      'sample': sample,
    };
  }

  factory Part.fromJson(Map<String, dynamic> json, String id) {
    return Part(
      id: id,
      name: json['name']?.toString() ?? '',
      machine: json['machine']?.toString() ?? '',
      critical: json['critical'] == true,
      qty: (json['qty'] as num?)?.toInt() ?? 0,
      min: (json['min'] as num?)?.toInt() ?? 0,
      lead: (json['lead'] as num?)?.toInt(),
      supplier: json['supplier']?.toString() ?? '',
      cost: (json['cost'] as num?)?.toDouble() ?? 0.0,
      loc: json['loc']?.toString() ?? '',
      sample: json['sample'] == true,
    );
  }
}
