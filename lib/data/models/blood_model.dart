class Blood {
  final String? id;
  final String bloodBankId;
  final String bloodType;
  final String rhFactor;
  final BloodComponents components;
  final DateTime? createdAt;

  const Blood({
    this.id,
    required this.bloodBankId,
    required this.bloodType,
    required this.rhFactor,
    required this.components,
    this.createdAt,
  });

  factory Blood.fromJson(Map<String, dynamic> json) {
    return Blood(
      id: json['_id'] as String?,
      bloodBankId: json['bloodBankId'] as String,
      bloodType: json['bloodType'] as String,
      rhFactor: json['rhFactor'] as String,
      components: BloodComponents.fromJson(
        json['components'] as Map<String, dynamic>? ?? {},
      ),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'bloodBankId': bloodBankId,
      'bloodType': bloodType,
      'rhFactor': rhFactor,
      'components': components.toJson(),
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  Blood copyWith({
    String? id,
    String? bloodBankId,
    String? bloodType,
    String? rhFactor,
    BloodComponents? components,
    DateTime? createdAt,
  }) {
    return Blood(
      id: id ?? this.id,
      bloodBankId: bloodBankId ?? this.bloodBankId,
      bloodType: bloodType ?? this.bloodType,
      rhFactor: rhFactor ?? this.rhFactor,
      components: components ?? this.components,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class BloodComponents {
  final int wholeBlood;
  final int redBloodCells;
  final int whiteBloodCells;
  final int platelets;
  final int plasma;
  final int cryoprecipitate;

  const BloodComponents({
    this.wholeBlood = 0,
    this.redBloodCells = 0,
    this.whiteBloodCells = 0,
    this.platelets = 0,
    this.plasma = 0,
    this.cryoprecipitate = 0,
  });

  factory BloodComponents.fromJson(Map<String, dynamic> json) {
    return BloodComponents(
      wholeBlood: json['wholeBlood'] ?? 0,
      redBloodCells: json['redBloodCells'] ?? 0,
      whiteBloodCells: json['whiteBloodCells'] ?? 0,
      platelets: json['platelets'] ?? 0,
      plasma: json['plasma'] ?? 0,
      cryoprecipitate: json['cryoprecipitate'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'wholeBlood': wholeBlood,
      'redBloodCells': redBloodCells,
      'whiteBloodCells': whiteBloodCells,
      'platelets': platelets,
      'plasma': plasma,
      'cryoprecipitate': cryoprecipitate,
    };
  }

  BloodComponents copyWith({
    int? wholeBlood,
    int? redBloodCells,
    int? whiteBloodCells,
    int? platelets,
    int? plasma,
    int? cryoprecipitate,
  }) {
    return BloodComponents(
      wholeBlood: wholeBlood ?? this.wholeBlood,
      redBloodCells: redBloodCells ?? this.redBloodCells,
      whiteBloodCells: whiteBloodCells ?? this.whiteBloodCells,
      platelets: platelets ?? this.platelets,
      plasma: plasma ?? this.plasma,
      cryoprecipitate: cryoprecipitate ?? this.cryoprecipitate,
    );
  }
}
