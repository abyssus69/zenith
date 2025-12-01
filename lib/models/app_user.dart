class Usuario {
  final String id;
  final String nombre;
  final String apellido;
  final String email;
  final String? telefono;
  final RolUsuario rol;
  final String? imagenUrl;
  final bool activo;
  final DateTime fechaCreacion;
  final DateTime? ultimaConexion;
  final Map<String, dynamic>? permisos;
  final Map<String, dynamic>? informacionAdicional;

  Usuario({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.email,
    required this.rol,
    required this.activo,
    required this.fechaCreacion,
    this.telefono,
    this.imagenUrl,
    this.ultimaConexion,
    this.permisos,
    this.informacionAdicional,
  });

  String get nombreCompleto => '$nombre $apellido';

  factory Usuario.fromMap(Map<String, dynamic> map, String documentId) {
    return Usuario(
      id: documentId,
      nombre: map['nombre'] ?? '',
      apellido: map['apellido'] ?? '',
      email: map['email'] ?? '',
      telefono: map['telefono'],
      rol: RolUsuario.values.firstWhere(
        (e) => e.toString().split('.').last == map['rol'],
        orElse: () => RolUsuario.conductor,
      ),
      imagenUrl: map['imagenUrl'],
      activo: map['activo'] ?? true,
      fechaCreacion: DateTime.fromMillisecondsSinceEpoch(map['fechaCreacion']),
      ultimaConexion: map['ultimaConexion'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['ultimaConexion'])
          : null,
      permisos: map['permisos'],
      informacionAdicional: map['informacionAdicional'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'rol': rol.toString().split('.').last,
      'imagenUrl': imagenUrl,
      'activo': activo,
      'fechaCreacion': fechaCreacion.millisecondsSinceEpoch,
      'ultimaConexion': ultimaConexion?.millisecondsSinceEpoch,
      'permisos': permisos,
      'informacionAdicional': informacionAdicional,
    };
  }

  Usuario copyWith({
    String? id,
    String? nombre,
    String? apellido,
    String? email,
    String? telefono,
    RolUsuario? rol,
    String? imagenUrl,
    bool? activo,
    DateTime? fechaCreacion,
    DateTime? ultimaConexion,
    Map<String, dynamic>? permisos,
    Map<String, dynamic>? informacionAdicional,
  }) {
    return Usuario(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      rol: rol ?? this.rol,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      ultimaConexion: ultimaConexion ?? this.ultimaConexion,
      permisos: permisos ?? this.permisos,
      informacionAdicional: informacionAdicional ?? this.informacionAdicional,
    );
  }
}

enum RolUsuario {
  admin,
  manager,
  conductor,
}

extension RolUsuarioExtension on RolUsuario {
  String get nombre {
    switch (this) {
      case RolUsuario.admin:
        return 'Administrador';
      case RolUsuario.manager:
        return 'Gerente';
      case RolUsuario.conductor:
        return 'Conductor';
    }
  }
}