class Conductor {
  final String id;
  final String nombre;
  final String apellido;
  final String cedula;
  final String telefono;
  final String email;
  final String licencia;
  final TipoLicencia tipoLicencia;
  final DateTime fechaVencimientoLicencia;
  final EstadoConductor estado;
  final String? vehiculoAsignado;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;

  const Conductor({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.cedula,
    required this.telefono,
    required this.email,
    required this.licencia,
    required this.tipoLicencia,
    required this.fechaVencimientoLicencia,
    required this.estado,
    this.vehiculoAsignado,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  String get nombreCompleto => '$nombre $apellido';
  
  // Getters adicionales para compatibilidad
  bool get licenciaVigente => DateTime.now().isBefore(fechaVencimientoLicencia);
  
  int get diasVencimientoLicencia {
    final hoy = DateTime.now();
    if (fechaVencimientoLicencia.isBefore(hoy)) return -1;
    return fechaVencimientoLicencia.difference(hoy).inDays;
  }
  
  DateTime get fechaNacimiento => DateTime.now().subtract(Duration(days: 25 * 365)); // Mock
  String get direccion => 'Sin dirección'; // Mock
  String get numeroLicencia => licencia;
  int get experienciaAnios => 5; // Mock
  int get edad => DateTime.now().year - fechaNacimiento.year;

  factory Conductor.crear({
    String? id,
    required String nombre,
    required String apellido,
    required String cedula,
    required String telefono,
    required String email,
    required String licencia,
    required TipoLicencia tipoLicencia,
    required DateTime fechaVencimientoLicencia,
    required EstadoConductor estado,
    String? vehiculoAsignado,
  }) {
    final ahora = DateTime.now();
    return Conductor(
      id: id ?? '',
      nombre: nombre,
      apellido: apellido,
      cedula: cedula,
      telefono: telefono,
      email: email,
      licencia: licencia,
      tipoLicencia: tipoLicencia,
      fechaVencimientoLicencia: fechaVencimientoLicencia,
      estado: estado,
      vehiculoAsignado: vehiculoAsignado,
      fechaCreacion: ahora,
      fechaActualizacion: ahora,
    );
  }

  factory Conductor.fromJson(Map<String, dynamic> json) {
    return Conductor(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      apellido: json['apellido'] as String,
      cedula: json['cedula'] as String,
      telefono: json['telefono'] as String,
      email: json['email'] as String,
      licencia: json['licencia'] as String,
      tipoLicencia: TipoLicencia.values.firstWhere(
        (e) => e.toString().split('.').last == json['tipoLicencia'],
        orElse: () => TipoLicencia.b1,
      ),
      fechaVencimientoLicencia: DateTime.parse(json['fechaVencimientoLicencia']),
      estado: EstadoConductor.values.firstWhere(
        (e) => e.toString().split('.').last == json['estado'],
        orElse: () => EstadoConductor.activo,
      ),
      vehiculoAsignado: json['vehiculoAsignado'] as String?,
      fechaCreacion: DateTime.parse(json['fechaCreacion']),
      fechaActualizacion: DateTime.parse(json['fechaActualizacion']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'cedula': cedula,
      'telefono': telefono,
      'email': email,
      'licencia': licencia,
      'tipoLicencia': tipoLicencia.toString().split('.').last,
      'fechaVencimientoLicencia': fechaVencimientoLicencia.toIso8601String(),
      'estado': estado.toString().split('.').last,
      'vehiculoAsignado': vehiculoAsignado,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'fechaActualizacion': fechaActualizacion.toIso8601String(),
    };
  }

  Conductor copyWith({
    String? id,
    String? nombre,
    String? apellido,
    String? cedula,
    String? telefono,
    String? email,
    String? licencia,
    TipoLicencia? tipoLicencia,
    DateTime? fechaVencimientoLicencia,
    EstadoConductor? estado,
    String? vehiculoAsignado,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  }) {
    return Conductor(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      cedula: cedula ?? this.cedula,
      telefono: telefono ?? this.telefono,
      email: email ?? this.email,
      licencia: licencia ?? this.licencia,
      tipoLicencia: tipoLicencia ?? this.tipoLicencia,
      fechaVencimientoLicencia: fechaVencimientoLicencia ?? this.fechaVencimientoLicencia,
      estado: estado ?? this.estado,
      vehiculoAsignado: vehiculoAsignado ?? this.vehiculoAsignado,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  bool get licenciaPorVencer {
    final ahora = DateTime.now();
    return fechaVencimientoLicencia.isBefore(ahora.add(const Duration(days: 30)));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Conductor && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum TipoLicencia {
  a1,
  a2,
  b1,
  b2,
  c1,
  c2,
  c3,
}

enum EstadoConductor {
  activo,
  inactivo,
  suspendido,
  vacaciones,
}

extension TipoLicenciaExtension on TipoLicencia {
  String get nombre {
    switch (this) {
      case TipoLicencia.a1:
        return 'A1 - Motocicleta hasta 125cc';
      case TipoLicencia.a2:
        return 'A2 - Motocicleta mayor a 125cc';
      case TipoLicencia.b1:
        return 'B1 - Automóvil particular';
      case TipoLicencia.b2:
        return 'B2 - Camioneta y taxi';
      case TipoLicencia.c1:
        return 'C1 - Camión rígido';
      case TipoLicencia.c2:
        return 'C2 - Camión articulado';
      case TipoLicencia.c3:
        return 'C3 - Vehículo articulado';
    }
  }

  String get displayName => nombre;
  String get codigo => toString().split('.').last.toUpperCase();
}

extension EstadoConductorExtension on EstadoConductor {
  String get nombre {
    switch (this) {
      case EstadoConductor.activo:
        return 'Activo';
      case EstadoConductor.inactivo:
        return 'Inactivo';
      case EstadoConductor.suspendido:
        return 'Suspendido';
      case EstadoConductor.vacaciones:
        return 'En Vacaciones';
    }
  }
  
  String get displayName => nombre;
}