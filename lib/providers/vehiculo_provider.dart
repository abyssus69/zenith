import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/vehicle.dart';

class VehiculoProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Vehiculo> _vehiculos = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Vehiculo> get vehiculos => _vehiculos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Filtros
  List<Vehiculo> get vehiculosActivos => 
      _vehiculos.where((v) => v.estado == EstadoVehiculo.disponible).toList();
  
  List<Vehiculo> get vehiculosEnMantenimiento => 
      _vehiculos.where((v) => v.estado == EstadoVehiculo.enMantenimiento).toList();
  
  List<Vehiculo> get vehiculosEnUso => 
      _vehiculos.where((v) => v.estado == EstadoVehiculo.enUso).toList();

  VehiculoProvider() {
    _initListener();
  }

  Future<void> cargarVehiculos() async {
    try {
      _setLoading(true);
      _clearError();

      final snapshot = await _firestore.collection('vehiculos').get();
      _vehiculos = snapshot.docs
          .map((doc) => Vehiculo.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
      
      // Ordenar por fecha de creación (más recientes primero)
      _vehiculos.sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion));
      
      notifyListeners();
    } catch (error) {
      _setError('Error al cargar vehículos: $error');
    } finally {
      _setLoading(false);
    }
  }

  void _initListener() {
    _firestore.collection('vehiculos').snapshots().listen((snapshot) {
      _vehiculos = snapshot.docs
          .map((doc) => Vehiculo.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
      
      // Ordenar por fecha de creación (más recientes primero)
      _vehiculos.sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion));
      
      notifyListeners();
    }).onError((error) {
      _setError('Error al cargar vehículos: $error');
    });
  }

  Future<bool> agregarVehiculo(Vehiculo vehiculo) async {
    try {
      _setLoading(true);
      _clearError();

      final vehiculoData = vehiculo.toJson();
      vehiculoData.remove('id'); // Firestore genera el ID automáticamente
      
      await _firestore.collection('vehiculos').add(vehiculoData);
      return true;
    } catch (e) {
      _setError('Error al agregar vehículo: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> actualizarVehiculo(Vehiculo vehiculo) async {
    try {
      _setLoading(true);
      _clearError();

      final vehiculoActualizado = vehiculo.copyWith(
        fechaActualizacion: DateTime.now(),
      );

      final vehiculoData = vehiculoActualizado.toJson();
      vehiculoData.remove('id');
      
      await _firestore
          .collection('vehiculos')
          .doc(vehiculo.id)
          .update(vehiculoData);
      
      return true;
    } catch (e) {
      _setError('Error al actualizar vehículo: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> eliminarVehiculo(String vehiculoId) async {
    try {
      _setLoading(true);
      _clearError();

      await _firestore.collection('vehiculos').doc(vehiculoId).delete();
      return true;
    } catch (e) {
      _setError('Error al eliminar vehículo: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> cambiarEstadoVehiculo(String vehiculoId, EstadoVehiculo nuevoEstado) async {
    try {
      _setLoading(true);
      _clearError();

      await _firestore.collection('vehiculos').doc(vehiculoId).update({
        'estado': nuevoEstado.toString().split('.').last,
        'fechaActualizacion': DateTime.now().toIso8601String(),
      });
      
      return true;
    } catch (e) {
      _setError('Error al cambiar estado del vehículo: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> actualizarKilometraje(String vehiculoId, double nuevoKilometraje) async {
    try {
      _setLoading(true);
      _clearError();

      await _firestore.collection('vehiculos').doc(vehiculoId).update({
        'kilometraje': nuevoKilometraje,
        'fechaActualizacion': DateTime.now().toIso8601String(),
      });
      
      return true;
    } catch (e) {
      _setError('Error al actualizar kilometraje: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Buscar vehículos
  List<Vehiculo> buscarVehiculos(String consulta) {
    if (consulta.isEmpty) return _vehiculos;

    final consultaLower = consulta.toLowerCase();
    return _vehiculos.where((vehiculo) {
      return vehiculo.matricula.toLowerCase().contains(consultaLower) ||
             vehiculo.modelo.toLowerCase().contains(consultaLower) ||
             vehiculo.marca.toLowerCase().contains(consultaLower);
    }).toList();
  }

  // Filtrar por tipo
  List<Vehiculo> filtrarPorTipo(TipoVehiculo tipo) {
    return _vehiculos.where((v) => v.tipo == tipo).toList();
  }

  // Filtrar por estado
  List<Vehiculo> filtrarPorEstado(EstadoVehiculo estado) {
    return _vehiculos.where((v) => v.estado == estado).toList();
  }

  // Obtener vehículo por ID
  Vehiculo? obtenerVehiculoPorId(String id) {
    try {
      return _vehiculos.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }

  // Verificar si matrícula existe
  bool matriculaExiste(String matricula, [String? excludeId]) {
    return _vehiculos.any((v) => 
        v.matricula.toLowerCase() == matricula.toLowerCase() && 
        v.id != excludeId);
  }

  // Estadísticas
  Map<String, int> get estadisticas {
    return {
      'total': _vehiculos.length,
      'disponibles': vehiculosActivos.length,
      'enUso': vehiculosEnUso.length,
      'mantenimiento': vehiculosEnMantenimiento.length,
      'fueraServicio': _vehiculos.where((v) => v.estado == EstadoVehiculo.fueraDeServicio).length,
    };
  }

  // Vehículos que necesitan mantenimiento pronto
  List<Vehiculo> get vehiculosProximoMantenimiento {
    return _vehiculos.where((v) => v.necesitaMantenimiento).toList();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}