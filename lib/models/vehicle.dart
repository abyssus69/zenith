class Vehiculo {
  final String id;
  final String matricula;
  final String modelo;
  final String marca;
  final int ano;
  final double kilometraje;
  final TipoVehiculo tipo;
  final EstadoVehiculo estado;
  final double? capacidadCarga;
  final String? color;
  final String? numeroChasis;
  final String? numeroMotor;
  final DateTime? fechaCompra;
  final DateTime? fechaVencimientoSeguro;
  final DateTime? fechaVencimientoTecnomecanica;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;

  const Vehiculo({
    required this.id,
    required this.matricula,
    required this.modelo,
    this.marca = '',
    required this.ano,
    required this.kilometraje,
    required this.tipo,
    required this.estado,
    this.capacidadCarga,
    this.color,
    this.numeroChasis,
    this.numeroMotor,
    this.fechaCompra,
    this.fechaVencimientoSeguro,
    this.fechaVencimientoTecnomecanica,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  // Getters adicionales para compatibilidad
  String get placa => matricula;
  int get anio => ano;

  // Constructor de fábrica para crear vehículo con fechas automáticas
  factory Vehiculo.crear({
    String? id,
    required String matricula,
    required String modelo,
    String marca = '',
    required int ano,
    required double kilometraje,
    required TipoVehiculo tipo,
    required EstadoVehiculo estado,
    double? capacidadCarga,
    String? color,
    String? numeroChasis,
    String? numeroMotor,
    DateTime? fechaCompra,
    DateTime? fechaVencimientoSeguro,
    DateTime? fechaVencimientoTecnomecanica,
    DateTime? fechaRegistro,
    DateTime? fechaActualizacion,
  }) {
    final ahora = DateTime.now();
    return Vehiculo(
      id: id ?? '',
      matricula: matricula,
      modelo: modelo,
      marca: marca,
      ano: ano,
      kilometraje: kilometraje,
      tipo: tipo,
      estado: estado,
      capacidadCarga: capacidadCarga,
      color: color,
      numeroChasis: numeroChasis,
      numeroMotor: numeroMotor,
      fechaCompra: fechaCompra,
      fechaVencimientoSeguro: fechaVencimientoSeguro,
      fechaVencimientoTecnomecanica: fechaVencimientoTecnomecanica,
      fechaCreacion: fechaRegistro ?? ahora,
      fechaActualizacion: fechaActualizacion ?? ahora,
    );
  }

  factory Vehiculo.fromJson(Map<String, dynamic> json) {
    return Vehiculo(
      id: json['id'] as String,
      matricula: json['matricula'] as String,
      modelo: json['modelo'] as String,
      marca: json['marca'] as String? ?? '',
      ano: json['ano'] as int,
      kilometraje: (json['kilometraje'] as num).toDouble(),
      tipo: TipoVehiculo.values.firstWhere(
        (e) => e.toString().split('.').last == json['tipo'],
        orElse: () => TipoVehiculo.camion,
      ),
      estado: EstadoVehiculo.values.firstWhere(
        (e) => e.toString().split('.').last == json['estado'],
        orElse: () => EstadoVehiculo.disponible,
      ),
      capacidadCarga: json['capacidadCarga'] != null ? (json['capacidadCarga'] as num).toDouble() : null,
      color: json['color'] as String?,
      numeroChasis: json['numeroChasis'] as String?,
      numeroMotor: json['numeroMotor'] as String?,
      fechaCompra: json['fechaCompra'] != null ? DateTime.parse(json['fechaCompra']) : null,
      fechaVencimientoSeguro: json['fechaVencimientoSeguro'] != null
          ? DateTime.parse(json['fechaVencimientoSeguro']) : null,
      fechaVencimientoTecnomecanica: json['fechaVencimientoTecnomecanica'] != null
          ? DateTime.parse(json['fechaVencimientoTecnomecanica']) : null,
      fechaCreacion: DateTime.parse(json['fechaCreacion']),
      fechaActualizacion: DateTime.parse(json['fechaActualizacion']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'matricula': matricula,
      'modelo': modelo,
      'marca': marca,
      'ano': ano,
      'kilometraje': kilometraje,
      'tipo': tipo.toString().split('.').last,
      'estado': estado.toString().split('.').last,
      'capacidadCarga': capacidadCarga,
      'color': color,
      'numeroChasis': numeroChasis,
      'numeroMotor': numeroMotor,
      'fechaCompra': fechaCompra?.toIso8601String(),
      'fechaVencimientoSeguro': fechaVencimientoSeguro?.toIso8601String(),
      'fechaVencimientoTecnomecanica': fechaVencimientoTecnomecanica?.toIso8601String(),
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'fechaActualizacion': fechaActualizacion.toIso8601String(),
    };
  }

  Vehiculo copyWith({
    String? id,
    String? matricula,
    String? modelo,
    String? marca,
    int? ano,
    double? kilometraje,
    TipoVehiculo? tipo,
    EstadoVehiculo? estado,
    double? capacidadCarga,
    String? color,
    String? numeroChasis,
    String? numeroMotor,
    DateTime? fechaCompra,
    DateTime? fechaVencimientoSeguro,
    DateTime? fechaVencimientoTecnomecanica,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  }) {
    return Vehiculo(
      id: id ?? this.id,
      matricula: matricula ?? this.matricula,
      modelo: modelo ?? this.modelo,
      marca: marca ?? this.marca,
      ano: ano ?? this.ano,
      kilometraje: kilometraje ?? this.kilometraje,
      tipo: tipo ?? this.tipo,
      estado: estado ?? this.estado,
      capacidadCarga: capacidadCarga ?? this.capacidadCarga,
      color: color ?? this.color,
      numeroChasis: numeroChasis ?? this.numeroChasis,
      numeroMotor: numeroMotor ?? this.numeroMotor,
      fechaCompra: fechaCompra ?? this.fechaCompra,
      fechaVencimientoSeguro: fechaVencimientoSeguro ?? this.fechaVencimientoSeguro,
      fechaVencimientoTecnomecanica: fechaVencimientoTecnomecanica ?? this.fechaVencimientoTecnomecanica,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  bool get necesitaMantenimiento {
    final ahora = DateTime.now();
    return (fechaVencimientoSeguro != null && fechaVencimientoSeguro!.isBefore(ahora.add(const Duration(days: 30)))) ||
           (fechaVencimientoTecnomecanica != null && fechaVencimientoTecnomecanica!.isBefore(ahora.add(const Duration(days: 30))));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Vehiculo && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum TipoVehiculo {
  camion,
  furgoneta,
  automovil,
  motocicleta,
}

enum EstadoVehiculo {
  disponible,
  enUso,
  enMantenimiento,
  fueraDeServicio,
}

extension TipoVehiculoExtension on TipoVehiculo {
  String get nombre {
    switch (this) {
      case TipoVehiculo.camion:
        return 'Camión';
      case TipoVehiculo.furgoneta:
        return 'Furgoneta';
      case TipoVehiculo.automovil:
        return 'Automóvil';
      case TipoVehiculo.motocicleta:
        return 'Motocicleta';
    }
  }
  
  String get displayName => nombre;
}

extension EstadoVehiculoExtension on EstadoVehiculo {
  String get nombre {
    switch (this) {
      case EstadoVehiculo.disponible:
        return 'Disponible';
      case EstadoVehiculo.enUso:
        return 'En Uso';
      case EstadoVehiculo.enMantenimiento:
        return 'En Mantenimiento';
      case EstadoVehiculo.fueraDeServicio:
        return 'Fuera de Servicio';
    }
  }
  
  String get displayName => nombre;
}