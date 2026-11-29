class Machine {
  final String id;
  final String code;
  final String name;
  final String category;
  final String make;
  final String model;
  final String serial;
  final String year;
  final String location;
  final String power;
  final String crit; // 'A', 'B', 'C'
  final String status; // 'Running', 'Under repair', 'Standby', 'Retired'
  final String purchaseDate; // YYYY-MM-DD
  final String warrantyEnd; // YYYY-MM-DD
  final double purchaseCost;
  final double replaceCost;
  final double lifeYears;
  final String supplier;
  final String supplierContact;
  final String docNote;
  final String notes;
  final Map<String, bool> docs; // manual, elec, parts, lube
  final bool sample;

  const Machine({
    required this.id,
    this.code = 'E00',
    required this.name,
    this.category = '',
    this.make = '',
    this.model = '',
    this.serial = '',
    this.year = '',
    this.location = '',
    this.power = '',
    this.crit = 'B',
    this.status = 'Running',
    this.purchaseDate = '',
    this.warrantyEnd = '',
    this.purchaseCost = 0.0,
    this.replaceCost = 0.0,
    this.lifeYears = 0.0,
    this.supplier = '',
    this.supplierContact = '',
    this.docNote = '',
    this.notes = '',
    this.docs = const {},
    this.sample = false,
  });

  int get documentsCount => docs.values.where((v) => v == true).length;

  Machine copyWith({
    String? id,
    String? code,
    String? name,
    String? category,
    String? make,
    String? model,
    String? serial,
    String? year,
    String? location,
    String? power,
    String? crit,
    String? status,
    String? purchaseDate,
    String? warrantyEnd,
    double? purchaseCost,
    double? replaceCost,
    double? lifeYears,
    String? supplier,
    String? supplierContact,
    String? docNote,
    String? notes,
    Map<String, bool>? docs,
    bool? sample,
  }) {
    return Machine(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      category: category ?? this.category,
      make: make ?? this.make,
      model: model ?? this.model,
      serial: serial ?? this.serial,
      year: year ?? this.year,
      location: location ?? this.location,
      power: power ?? this.power,
      crit: crit ?? this.crit,
      status: status ?? this.status,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      warrantyEnd: warrantyEnd ?? this.warrantyEnd,
      purchaseCost: purchaseCost ?? this.purchaseCost,
      replaceCost: replaceCost ?? this.replaceCost,
      lifeYears: lifeYears ?? this.lifeYears,
      supplier: supplier ?? this.supplier,
      supplierContact: supplierContact ?? this.supplierContact,
      docNote: docNote ?? this.docNote,
      notes: notes ?? this.notes,
      docs: docs ?? this.docs,
      sample: sample ?? this.sample,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'category': category,
      'make': make,
      'model': model,
      'serial': serial,
      'year': year,
      'location': location,
      'power': power,
      'crit': crit,
      'status': status,
      'purchaseDate': purchaseDate,
      'warrantyEnd': warrantyEnd,
      'purchaseCost': purchaseCost,
      'replaceCost': replaceCost,
      'lifeYears': lifeYears,
      'supplier': supplier,
      'supplierContact': supplierContact,
      'docNote': docNote,
      'notes': notes,
      'docs': docs,
      'sample': sample,
    };
  }

  factory Machine.fromJson(Map<String, dynamic> json, String id) {
    final rawDocs = json['docs'];
    Map<String, bool> parsedDocs = {};
    if (rawDocs is Map) {
      rawDocs.forEach((k, v) {
        parsedDocs[k.toString()] = v == true;
      });
    }

    return Machine(
      id: id,
      code: json['code']?.toString() ?? 'E00',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      make: json['make']?.toString() ?? '',
      model: json['model']?.toString() ?? '',
      serial: json['serial']?.toString() ?? '',
      year: json['year']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      power: json['power']?.toString() ?? '',
      crit: json['crit']?.toString() ?? 'B',
      status: json['status']?.toString() ?? 'Running',
      purchaseDate: json['purchaseDate']?.toString() ?? '',
      warrantyEnd: json['warrantyEnd']?.toString() ?? '',
      purchaseCost: (json['purchaseCost'] as num?)?.toDouble() ?? 0.0,
      replaceCost: (json['replaceCost'] as num?)?.toDouble() ?? 0.0,
      lifeYears: (json['lifeYears'] as num?)?.toDouble() ?? 0.0,
      supplier: json['supplier']?.toString() ?? '',
      supplierContact: json['supplierContact']?.toString() ?? '',
      docNote: json['docNote']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      docs: parsedDocs,
      sample: json['sample'] == true,
    );
  }
}
