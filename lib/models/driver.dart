class Driver {
  final String id;
  final String name;
  final String lastName;
  final String email;
  final String? phone;
  final String licenseNumber;
  final String licenseType;
  final DateTime licenseExpiration;
  final String? imageUrl;
  final String status; // activo, inactivo, suspendido
  final String? assignedVehicleId;
  final DateTime createdAt;
  final Map<String, dynamic>? additionalInfo;

  Driver({
    required this.id,
    required this.name,
    required this.lastName,
    required this.email,
    required this.licenseNumber,
    required this.licenseType,
    required this.licenseExpiration,
    required this.status,
    required this.createdAt,
    this.phone,
    this.imageUrl,
    this.assignedVehicleId,
    this.additionalInfo,
  });

  String get fullName => '$name $lastName';

  factory Driver.fromMap(Map<String, dynamic> map, String documentId) {
    return Driver(
      id: documentId,
      name: map['name'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      licenseNumber: map['licenseNumber'] ?? '',
      licenseType: map['licenseType'] ?? '',
      licenseExpiration: DateTime.fromMillisecondsSinceEpoch(map['licenseExpiration']),
      imageUrl: map['imageUrl'],
      status: map['status'] ?? 'activo',
      assignedVehicleId: map['assignedVehicleId'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      additionalInfo: map['additionalInfo'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'licenseNumber': licenseNumber,
      'licenseType': licenseType,
      'licenseExpiration': licenseExpiration.millisecondsSinceEpoch,
      'imageUrl': imageUrl,
      'status': status,
      'assignedVehicleId': assignedVehicleId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'additionalInfo': additionalInfo,
    };
  }

  Driver copyWith({
    String? id,
    String? name,
    String? lastName,
    String? email,
    String? phone,
    String? licenseNumber,
    String? licenseType,
    DateTime? licenseExpiration,
    String? imageUrl,
    String? status,
    String? assignedVehicleId,
    DateTime? createdAt,
    Map<String, dynamic>? additionalInfo,
  }) {
    return Driver(
      id: id ?? this.id,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseType: licenseType ?? this.licenseType,
      licenseExpiration: licenseExpiration ?? this.licenseExpiration,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      assignedVehicleId: assignedVehicleId ?? this.assignedVehicleId,
      createdAt: createdAt ?? this.createdAt,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }
}