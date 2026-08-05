class BloodBank {
  final String? id;
  final String name;
  final String address;
  final String? latitude;
  final String? longitude;
  final String contact;
  final String email;
  final String? password;
  final DateTime? createdAt;

  const BloodBank({
    this.id,
    required this.name,
    required this.address,
    this.latitude,
    this.longitude,
    required this.contact,
    required this.email,
    this.password,
    this.createdAt,
  });

  factory BloodBank.fromJson(Map<String, dynamic> json) {
    return BloodBank(
      id: json['_id'] as String?,
      name: json['name'] as String,
      address: json['address'] as String,
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,
      contact: json['contact'] as String,
      email: json['email'] as String,
      password: json['password'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'contact': contact,
      'email': email,
      if (password != null) 'password': password,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  BloodBank copyWith({
    String? id,
    String? name,
    String? address,
    String? latitude,
    String? longitude,
    String? contact,
    String? email,
    String? password,
    DateTime? createdAt,
  }) {
    return BloodBank(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      contact: contact ?? this.contact,
      email: email ?? this.email,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
