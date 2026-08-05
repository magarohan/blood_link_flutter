import 'blood_model.dart';

class HospitalBlood {
  final String? id;
  final String bloodType;
  final String rhFactor;
  final BloodComponents components;
  final DateTime? createdAt;

  const HospitalBlood({
    this.id,
    required this.bloodType,
    required this.rhFactor,
    required this.components,
    this.createdAt,
  });

  factory HospitalBlood.fromJson(Map<String, dynamic> json) {
    return HospitalBlood(
      id: json['_id'] as String?,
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
      'bloodType': bloodType,
      'rhFactor': rhFactor,
      'components': components.toJson(),
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  HospitalBlood copyWith({
    String? id,
    String? bloodType,
    String? rhFactor,
    BloodComponents? components,
    DateTime? createdAt,
  }) {
    return HospitalBlood(
      id: id ?? this.id,
      bloodType: bloodType ?? this.bloodType,
      rhFactor: rhFactor ?? this.rhFactor,
      components: components ?? this.components,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
