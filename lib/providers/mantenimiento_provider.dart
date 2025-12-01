import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/mantenimiento.dart';

class MantenimientoProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late CollectionReference _mantenimientosCollection;
  
  List<Mantenimiento> _mantenimientos = [];
  bool _isLoading = false;
  String? _errorMessage;

  MantenimientoProvider() {
    _mantenimientosCollection = _firestore.collection('mantenimientos');
  }

  List<Mantenimiento> get mantenimientos => _mantenimientos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Map<String, int> get estadisticas {
    return {
      'programados': _mantenimientos.where((m) => m.estado == EstadoMantenimiento.programado).length,
      'enProgreso': _mantenimientos.where((m) => m.estado == EstadoMantenimiento.enProgreso).length,
      'completados': _mantenimientos.where((m) => m.estado == EstadoMantenimiento.completado).length,
      'cancelados': _mantenimientos.where((m) => m.estado == EstadoMantenimiento.cancelado).length,
      'vencidos': _mantenimientos.where((m) => 
          m.estado == EstadoMantenimiento.programado && 
          m.fechaProgramada.isBefore(DateTime.now())).length,
      'costoTotal': _mantenimientos.fold(0, (total, m) => total + m.costo.round()),
    };
  }

  Future<void> cargarMantenimientos() async {
    try {
      _setLoading(true);
      _clearError();

      final snapshot = await _mantenimientosCollection
          .orderBy('fechaProgramada', descending: true)
          .get();

      final docs = snapshot.docs;
      _mantenimientos = docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return Mantenimiento.fromJson(data);
      }).toList();

      notifyListeners();
    } catch (e) {
      _setError('Error al cargar mantenimientos: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> crearMantenimiento(Mantenimiento mantenimiento) async {
    try {
      _setLoading(true);
      _clearError();

      final docRef = await _mantenimientosCollection.add(mantenimiento.toJson());
      
      final mantenimientoConId = mantenimiento.copyWith(id: docRef.id);
      _mantenimientos.insert(0, mantenimientoConId);
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Error al crear mantenimiento: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> actualizarMantenimiento(Mantenimiento mantenimiento) async {
    try {
      _setLoading(true);
      _clearError();

      await _mantenimientosCollection.doc(mantenimiento.id).update(mantenimiento.toJson());

      final index = _mantenimientos.indexWhere((m) => m.id == mantenimiento.id);
      if (index != -1) {
        _mantenimientos[index] = mantenimiento;
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      _setError('Error al actualizar mantenimiento: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> actualizarEstado(String id, EstadoMantenimiento nuevoEstado) async {
    try {
      _setLoading(true);
      _clearError();

      final mantenimiento = _mantenimientos.firstWhere((m) => m.id == id);
      
      Map<String, dynamic> updates = {
        'estado': nuevoEstado.toString().split('.').last,
        'fechaActualizacion': DateTime.now().toIso8601String(),
      };

      // Agregar fechas específicas según el estado
      if (nuevoEstado == EstadoMantenimiento.enProgreso) {
        updates['fechaRealizada'] = DateTime.now().toIso8601String();
      } else if (nuevoEstado == EstadoMantenimiento.completado) {
        updates['fechaRealizada'] = DateTime.now().toIso8601String();
      }

      await _mantenimientosCollection.doc(id).update(updates);

      final updatedMantenimiento = mantenimiento.copyWith(
        estado: nuevoEstado,
        fechaRealizada: nuevoEstado == EstadoMantenimiento.enProgreso || 
                      nuevoEstado == EstadoMantenimiento.completado 
                      ? DateTime.now() : mantenimiento.fechaRealizada,
      );

      final index = _mantenimientos.indexWhere((m) => m.id == id);
      if (index != -1) {
        _mantenimientos[index] = updatedMantenimiento;
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      _setError('Error al actualizar estado: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> eliminarMantenimiento(String id) async {
    try {
      _setLoading(true);
      _clearError();

      await _mantenimientosCollection.doc(id).delete();

      _mantenimientos.removeWhere((m) => m.id == id);
      notifyListeners();
      
      return true;
    } catch (e) {
      _setError('Error al eliminar mantenimiento: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<Mantenimiento?> obtenerMantenimientoPorId(String id) async {
    try {
      final doc = await _mantenimientosCollection.doc(id).get();
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return Mantenimiento.fromJson(data);
      }
      
      return null;
    } catch (e) {
      _setError('Error al obtener mantenimiento: $e');
      return null;
    }
  }

  List<Mantenimiento> obtenerMantenimientosPorVehiculo(String vehiculoId) {
    return _mantenimientos.where((m) => m.vehiculoId == vehiculoId).toList();
  }

  List<Mantenimiento> get mantenimientosVencidos {
    return _mantenimientos.where((m) => 
        m.estado == EstadoMantenimiento.programado && 
        m.fechaProgramada.isBefore(DateTime.now())).toList();
  }

  List<Mantenimiento> get mantenimientosProximoVencimiento {
    final fechaLimite = DateTime.now().add(const Duration(days: 7));
    return _mantenimientos.where((m) => 
        m.estado == EstadoMantenimiento.programado && 
        m.fechaProgramada.isBefore(fechaLimite) &&
        m.fechaProgramada.isAfter(DateTime.now())).toList();
  }

  List<Mantenimiento> buscarMantenimientos(String query) {
    if (query.isEmpty) return _mantenimientos;
    
    final queryLower = query.toLowerCase();
    return _mantenimientos.where((mantenimiento) {
      return mantenimiento.descripcion.toLowerCase().contains(queryLower) ||
             mantenimiento.vehiculoId.toLowerCase().contains(queryLower) ||
             mantenimiento.taller.toLowerCase().contains(queryLower);
    }).toList();
  }

  double get costoTotalMantenimientos {
    return _mantenimientos.fold(0.0, (total, m) => total + m.costo);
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
  }

  @override
  void dispose() {
    super.dispose();
  }
}