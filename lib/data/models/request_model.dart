import 'blood_model.dart';

class Request {
  final String? id;
  final String name;
  final String bloodType;
  final String rhFactor;
  final String location;
  final BloodComponents components;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Request({
    this.id,
    required this.name,
    required this.bloodType,
    required this.rhFactor,
    required this.location,
    required this.components,
    this.createdAt,
    this.updatedAt,
  });

  factory Request.fromJson(Map<String, dynamic> json) {
    return Request(
      id: json['_id'] as String?,
      name: json['name'] as String,
      bloodType: json['bloodType'] as String,
      rhFactor: json['rhFactor'] as String,
      location: json['location'] as String,
      components: BloodComponents.fromJson(
        json['components'] as Map<String, dynamic>? ?? {},
      ),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'name': name,
      'bloodType': bloodType,
      'rhFactor': rhFactor,
      'location': location,
      'components': components.toJson(),
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  Request copyWith({
    String? id,
    String? name,
    String? bloodType,
    String? rhFactor,
    String? location,
    BloodComponents? components,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Request(
      id: id ?? this.id,
      name: name ?? this.name,
      bloodType: bloodType ?? this.bloodType,
      rhFactor: rhFactor ?? this.rhFactor,
      location: location ?? this.location,
      components: components ?? this.components,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
