enum TipoConsumo {
  combustible,
  repuestos,
  mantenimiento,
  otros,
}

extension TipoConsumoExtension on TipoConsumo {
  String get displayName {
    switch (this) {
      case TipoConsumo.combustible:
        return 'Combustible';
      case TipoConsumo.repuestos:
        return 'Repuestos';
      case TipoConsumo.mantenimiento:
        return 'Mantenimiento';
      case TipoConsumo.otros:
        return 'Otros';
    }
  }
}

class Consumo {
  final String id;
  final String vehiculoId;
  final TipoConsumo tipo;
  final String descripcion;
  final double cantidad;
  final String unidad; // litros, unidades, kg, etc.
  final double costoUnitario;
  final double costoTotal;
  final DateTime fecha;
  final String? proveedor;
  final String? observaciones;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;

  const Consumo({
    required this.id,
    required this.vehiculoId,
    required this.tipo,
    required this.descripcion,
    required this.cantidad,
    required this.unidad,
    required this.costoUnitario,
    required this.costoTotal,
    required this.fecha,
    this.proveedor,
    this.observaciones,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  factory Consumo.crear({
    String? id,
    required String vehiculoId,
    required TipoConsumo tipo,
    required String descripcion,
    required double cantidad,
    required String unidad,
    required double costoUnitario,
    DateTime? fecha,
    String? proveedor,
    String? observaciones,
  }) {
    final ahora = DateTime.now();
    final costoTotal = cantidad * costoUnitario;
    
    return Consumo(
      id: id ?? '',
      vehiculoId: vehiculoId,
      tipo: tipo,
      descripcion: descripcion,
      cantidad: cantidad,
      unidad: unidad,
      costoUnitario: costoUnitario,
      costoTotal: costoTotal,
      fecha: fecha ?? ahora,
      proveedor: proveedor,
      observaciones: observaciones,
      fechaCreacion: ahora,
      fechaActualizacion: ahora,
    );
  }

  factory Consumo.fromJson(Map<String, dynamic> json) {
    return Consumo(
      id: json['id'] ?? '',
      vehiculoId: json['vehiculoId'] ?? '',
      tipo: TipoConsumo.values.firstWhere(
        (e) => e.toString() == 'TipoConsumo.${json['tipo']}',
        orElse: () => TipoConsumo.otros,
      ),
      descripcion: json['descripcion'] ?? '',
      cantidad: (json['cantidad'] ?? 0.0).toDouble(),
      unidad: json['unidad'] ?? '',
      costoUnitario: (json['costoUnitario'] ?? 0.0).toDouble(),
      costoTotal: (json['costoTotal'] ?? 0.0).toDouble(),
      fecha: DateTime.parse(json['fecha'] ?? DateTime.now().toIso8601String()),
      proveedor: json['proveedor'],
      observaciones: json['observaciones'],
      fechaCreacion: DateTime.parse(json['fechaCreacion'] ?? DateTime.now().toIso8601String()),
      fechaActualizacion: DateTime.parse(json['fechaActualizacion'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehiculoId': vehiculoId,
      'tipo': tipo.toString().split('.').last,
      'descripcion': descripcion,
      'cantidad': cantidad,
      'unidad': unidad,
      'costoUnitario': costoUnitario,
      'costoTotal': costoTotal,
      'fecha': fecha.toIso8601String(),
      'proveedor': proveedor,
      'observaciones': observaciones,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'fechaActualizacion': fechaActualizacion.toIso8601String(),
    };
  }

  Consumo copyWith({
    String? id,
    String? vehiculoId,
    TipoConsumo? tipo,
    String? descripcion,
    double? cantidad,
    String? unidad,
    double? costoUnitario,
    double? costoTotal,
    DateTime? fecha,
    String? proveedor,
    String? observaciones,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  }) {
    return Consumo(
      id: id ?? this.id,
      vehiculoId: vehiculoId ?? this.vehiculoId,
      tipo: tipo ?? this.tipo,
      descripcion: descripcion ?? this.descripcion,
      cantidad: cantidad ?? this.cantidad,
      unidad: unidad ?? this.unidad,
      costoUnitario: costoUnitario ?? this.costoUnitario,
      costoTotal: costoTotal ?? this.costoTotal,
      fecha: fecha ?? this.fecha,
      proveedor: proveedor ?? this.proveedor,
      observaciones: observaciones ?? this.observaciones,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? DateTime.now(),
    );
  }
}