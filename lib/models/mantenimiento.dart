class Mantenimiento {
  final String id;
  final String vehiculoId;
  final TipoMantenimiento tipo;
  final String descripcion;
  final double costo;
  final DateTime fechaProgramada;
  final DateTime? fechaRealizada;
  final EstadoMantenimiento estado;
  final String? proveedor;
  final double? kilometrajeAnterior;
  final double? kilometrajePosterior;
  final List<String> observaciones;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;

  const Mantenimiento({
    required this.id,
    required this.vehiculoId,
    required this.tipo,
    required this.descripcion,
    required this.costo,
    required this.fechaProgramada,
    this.fechaRealizada,
    required this.estado,
    this.proveedor,
    this.kilometrajeAnterior,
    this.kilometrajePosterior,
    this.observaciones = const [],
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  // Getters adicionales para compatibilidad
  String get taller => proveedor ?? '';
  int get kilometraje => kilometrajeAnterior?.toInt() ?? 0;
  DateTime? get fechaInicio => fechaRealizada;
  DateTime? get fechaCompletado => fechaRealizada;
  DateTime? get fechaFinalizacion => fechaRealizada;
  bool get esPrioritario => false; // Mock, se puede hacer configurable
  double get costoReal => costo;
  double get costoEstimado => costo;

  factory Mantenimiento.crear({
    String? id,
    required String vehiculoId,
    required TipoMantenimiento tipo,
    required String descripcion,
    required double costo,
    required DateTime fechaProgramada,
    DateTime? fechaRealizada,
    required EstadoMantenimiento estado,
    String? proveedor,
    double? kilometrajeAnterior,
    double? kilometrajePosterior,
    List<String>? observaciones,
  }) {
    final ahora = DateTime.now();
    return Mantenimiento(
      id: id ?? '',
      vehiculoId: vehiculoId,
      tipo: tipo,
      descripcion: descripcion,
      costo: costo,
      fechaProgramada: fechaProgramada,
      fechaRealizada: fechaRealizada,
      estado: estado,
      proveedor: proveedor,
      kilometrajeAnterior: kilometrajeAnterior,
      kilometrajePosterior: kilometrajePosterior,
      observaciones: observaciones ?? [],
      fechaCreacion: ahora,
      fechaActualizacion: ahora,
    );
  }

  factory Mantenimiento.fromJson(Map<String, dynamic> json) {
    return Mantenimiento(
      id: json['id'] as String,
      vehiculoId: json['vehiculoId'] as String,
      tipo: TipoMantenimiento.values.firstWhere(
        (e) => e.toString().split('.').last == json['tipo'],
        orElse: () => TipoMantenimiento.preventivo,
      ),
      descripcion: json['descripcion'] as String,
      costo: (json['costo'] as num).toDouble(),
      fechaProgramada: DateTime.parse(json['fechaProgramada']),
      fechaRealizada: json['fechaRealizada'] != null ? DateTime.parse(json['fechaRealizada']) : null,
      estado: EstadoMantenimiento.values.firstWhere(
        (e) => e.toString().split('.').last == json['estado'],
        orElse: () => EstadoMantenimiento.programado,
      ),
      proveedor: json['proveedor'] as String?,
      kilometrajeAnterior: json['kilometrajeAnterior'] != null ? (json['kilometrajeAnterior'] as num).toDouble() : null,
      kilometrajePosterior: json['kilometrajePosterior'] != null ? (json['kilometrajePosterior'] as num).toDouble() : null,
      observaciones: List<String>.from(json['observaciones'] ?? []),
      fechaCreacion: DateTime.parse(json['fechaCreacion']),
      fechaActualizacion: DateTime.parse(json['fechaActualizacion']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehiculoId': vehiculoId,
      'tipo': tipo.toString().split('.').last,
      'descripcion': descripcion,
      'costo': costo,
      'fechaProgramada': fechaProgramada.toIso8601String(),
      'fechaRealizada': fechaRealizada?.toIso8601String(),
      'estado': estado.toString().split('.').last,
      'proveedor': proveedor,
      'kilometrajeAnterior': kilometrajeAnterior,
      'kilometrajePosterior': kilometrajePosterior,
      'observaciones': observaciones,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'fechaActualizacion': fechaActualizacion.toIso8601String(),
    };
  }

  Mantenimiento copyWith({
    String? id,
    String? vehiculoId,
    TipoMantenimiento? tipo,
    String? descripcion,
    double? costo,
    DateTime? fechaProgramada,
    DateTime? fechaRealizada,
    EstadoMantenimiento? estado,
    String? proveedor,
    double? kilometrajeAnterior,
    double? kilometrajePosterior,
    List<String>? observaciones,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  }) {
    return Mantenimiento(
      id: id ?? this.id,
      vehiculoId: vehiculoId ?? this.vehiculoId,
      tipo: tipo ?? this.tipo,
      descripcion: descripcion ?? this.descripcion,
      costo: costo ?? this.costo,
      fechaProgramada: fechaProgramada ?? this.fechaProgramada,
      fechaRealizada: fechaRealizada ?? this.fechaRealizada,
      estado: estado ?? this.estado,
      proveedor: proveedor ?? this.proveedor,
      kilometrajeAnterior: kilometrajeAnterior ?? this.kilometrajeAnterior,
      kilometrajePosterior: kilometrajePosterior ?? this.kilometrajePosterior,
      observaciones: observaciones ?? this.observaciones,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  bool get estaVencido {
    return estado == EstadoMantenimiento.programado && fechaProgramada.isBefore(DateTime.now());
  }

  bool get proximoAVencer {
    final ahora = DateTime.now();
    return estado == EstadoMantenimiento.programado && 
           fechaProgramada.isAfter(ahora) && 
           fechaProgramada.isBefore(ahora.add(const Duration(days: 7)));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Mantenimiento && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum TipoMantenimiento {
  preventivo,
  correctivo,
  predictivo,
  rutinario,
}

enum EstadoMantenimiento {
  programado,
  enProgreso,
  completado,
  cancelado,
}

extension TipoMantenimientoExtension on TipoMantenimiento {
  String get nombre {
    switch (this) {
      case TipoMantenimiento.preventivo:
        return 'Preventivo';
      case TipoMantenimiento.correctivo:
        return 'Correctivo';
      case TipoMantenimiento.predictivo:
        return 'Predictivo';
      case TipoMantenimiento.rutinario:
        return 'Rutinario';
    }
  }
  
  String get displayName => nombre;
}

extension EstadoMantenimientoExtension on EstadoMantenimiento {
  String get nombre {
    switch (this) {
      case EstadoMantenimiento.programado:
        return 'Programado';
      case EstadoMantenimiento.enProgreso:
        return 'En Progreso';
      case EstadoMantenimiento.completado:
        return 'Completado';
      case EstadoMantenimiento.cancelado:
        return 'Cancelado';
    }
  }
  
  String get displayName => nombre;
}