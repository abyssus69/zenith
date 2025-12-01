import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/conductor.dart';

class ConductorProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late CollectionReference _conductoresCollection;
  
  List<Conductor> _conductores = [];
  bool _isLoading = false;
  String? _errorMessage;

  ConductorProvider() {
    _conductoresCollection = _firestore.collection('conductores');
  }

  List<Conductor> get conductores => _conductores;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Map<String, int> get estadisticas {
    return {
      'total': _conductores.length,
      'activos': _conductores.where((c) => c.estado == EstadoConductor.activo).length,
      'inactivos': _conductores.where((c) => c.estado == EstadoConductor.inactivo).length,
      'suspendidos': _conductores.where((c) => c.estado == EstadoConductor.suspendido).length,
      'vacaciones': _conductores.where((c) => c.estado == EstadoConductor.vacaciones).length,
      'licenciasVencidas': _conductores.where((c) => !c.licenciaVigente).length,
      'licenciasPorVencer': _conductores.where((c) => c.licenciaVigente && c.diasVencimientoLicencia <= 30).length,
    };
  }

  List<Conductor> get conductoresActivos => 
      _conductores.where((c) => c.estado == EstadoConductor.activo).toList();

  Future<void> cargarConductores() async {
    try {
      _setLoading(true);
      _clearError();

      final snapshot = await _conductoresCollection
          .orderBy('fechaCreacion', descending: true)
          .get();

      final docs = snapshot.docs;
      _conductores = docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return Conductor.fromJson(data);
      }).toList();

      notifyListeners();
    } catch (e) {
      _setError('Error al cargar conductores: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> crearConductor(Conductor conductor) async {
    try {
      _setLoading(true);
      _clearError();

      final docRef = await _conductoresCollection.add(conductor.toJson());
      
      // Crear una nueva instancia con el ID generado
      final conductorConId = conductor.copyWith(id: docRef.id);
      _conductores.insert(0, conductorConId);
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Error al crear conductor: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> actualizarConductor(Conductor conductor) async {
    try {
      _setLoading(true);
      _clearError();

      await _conductoresCollection.doc(conductor.id).update(conductor.toJson());

      final index = _conductores.indexWhere((c) => c.id == conductor.id);
      if (index != -1) {
        _conductores[index] = conductor;
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      _setError('Error al actualizar conductor: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> eliminarConductor(String id) async {
    try {
      _setLoading(true);
      _clearError();

      await _conductoresCollection.doc(id).delete();

      _conductores.removeWhere((c) => c.id == id);
      notifyListeners();
      
      return true;
    } catch (e) {
      _setError('Error al eliminar conductor: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<Conductor?> obtenerConductorPorId(String id) async {
    try {
      final doc = await _conductoresCollection.doc(id).get();
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return Conductor.fromJson(data);
      }
      
      return null;
    } catch (e) {
      _setError('Error al obtener conductor: $e');
      return null;
    }
  }

  List<Conductor> buscarConductores(String query) {
    if (query.isEmpty) return _conductores;
    
    final queryLower = query.toLowerCase();
    return _conductores.where((conductor) {
      return conductor.nombre.toLowerCase().contains(queryLower) ||
             conductor.apellido.toLowerCase().contains(queryLower) ||
             conductor.cedula.contains(queryLower) ||
             conductor.email.toLowerCase().contains(queryLower);
    }).toList();
  }

  List<Conductor> get conductoresConLicenciaVencida =>
      _conductores.where((c) => !c.licenciaVigente).toList();

  List<Conductor> get conductoresConLicenciaPorVencer =>
      _conductores.where((c) => c.licenciaVigente && c.diasVencimientoLicencia <= 30).toList();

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