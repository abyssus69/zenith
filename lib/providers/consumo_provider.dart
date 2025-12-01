import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/consumo.dart';

class ConsumoProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'consumos';
  
  List<Consumo> _consumos = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  // Getters
  List<Consumo> get consumos => _consumos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Estadísticas calculadas
  double get gastoTotalMes {
    final ahora = DateTime.now();
    final inicioMes = DateTime(ahora.year, ahora.month, 1);
    return _consumos
        .where((c) => c.fecha.isAfter(inicioMes))
        .fold(0.0, (total, c) => total + c.costoTotal);
  }
  
  double get gastoTotalSemana {
    final ahora = DateTime.now();
    final inicioSemana = ahora.subtract(Duration(days: ahora.weekday - 1));
    return _consumos
        .where((c) => c.fecha.isAfter(inicioSemana))
        .fold(0.0, (total, c) => total + c.costoTotal);
  }
  
  Map<TipoConsumo, double> get gastosPorTipo {
    final gastos = <TipoConsumo, double>{};
    for (final tipo in TipoConsumo.values) {
      gastos[tipo] = _consumos
          .where((c) => c.tipo == tipo)
          .fold(0.0, (total, c) => total + c.costoTotal);
    }
    return gastos;
  }
  
  List<Consumo> getConsumosPorVehiculo(String vehiculoId) {
    return _consumos.where((c) => c.vehiculoId == vehiculoId).toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
  }
  
  List<Consumo> getConsumosPorTipo(TipoConsumo tipo) {
    return _consumos.where((c) => c.tipo == tipo).toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  // Cargar consumos desde Firebase y caché local
  Future<void> cargarConsumos() async {
    if (_isLoading) return;
    
    _setLoading(true);
    _clearError();
    
    try {
      // Intentar cargar desde Firebase
      await _cargarDesdeFirebase();
    } catch (e) {
      debugPrint('Error cargando desde Firebase: $e');
      // Si falla, cargar desde caché local
      await _cargarDesdeCache();
      _setError('Error de conexión. Mostrando datos locales.');
    } finally {
      _setLoading(false);
    }
  }
  
  Future<void> _cargarDesdeFirebase() async {
    final querySnapshot = await _firestore.collection(_collectionName).get();
    
    _consumos = querySnapshot.docs.map((doc) {
      final data = doc.data();
      return Consumo.fromJson(data);
    }).toList();
    
    // Ordenar por fecha más reciente
    _consumos.sort((a, b) => b.fecha.compareTo(a.fecha));
    
    // Guardar en caché local
    await _guardarEnCache();
    
    notifyListeners();
  }
  
  Future<void> _cargarDesdeCache() async {
    final prefs = await SharedPreferences.getInstance();
    final consumosJson = prefs.getString('consumos_cache');
    
    if (consumosJson != null) {
      final List<dynamic> consumosList = jsonDecode(consumosJson);
      _consumos = consumosList.map((json) => Consumo.fromJson(json)).toList();
      notifyListeners();
    }
  }
  
  Future<void> _guardarEnCache() async {
    final prefs = await SharedPreferences.getInstance();
    final consumosJson = jsonEncode(_consumos.map((c) => c.toJson()).toList());
    await prefs.setString('consumos_cache', consumosJson);
  }

  // Agregar nuevo consumo
  Future<bool> agregarConsumo(Consumo consumo) async {
    _setLoading(true);
    _clearError();
    
    try {
      // Intentar guardar en Firebase
      await _firestore.collection(_collectionName).doc(consumo.id).set(consumo.toJson());
      
      // Agregar a la lista local
      _consumos.add(consumo);
      _consumos.sort((a, b) => b.fecha.compareTo(a.fecha));
      
      // Guardar en caché
      await _guardarEnCache();
      
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error agregando consumo: $e');
      _setError('Error al guardar el consumo');
      _setLoading(false);
      return false;
    }
  }

  // Actualizar consumo existente
  Future<bool> actualizarConsumo(Consumo consumo) async {
    _setLoading(true);
    _clearError();
    
    try {
      final consumoActualizado = consumo.copyWith(
        fechaActualizacion: DateTime.now(),
      );
      
      // Actualizar en Firebase
      await _firestore.collection(_collectionName).doc(consumo.id).update(consumoActualizado.toJson());
      
      // Actualizar en la lista local
      final index = _consumos.indexWhere((c) => c.id == consumo.id);
      if (index != -1) {
        _consumos[index] = consumoActualizado;
        _consumos.sort((a, b) => b.fecha.compareTo(a.fecha));
      }
      
      // Guardar en caché
      await _guardarEnCache();
      
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error actualizando consumo: $e');
      _setError('Error al actualizar el consumo');
      _setLoading(false);
      return false;
    }
  }

  // Eliminar consumo
  Future<bool> eliminarConsumo(String consumoId) async {
    _setLoading(true);
    _clearError();
    
    try {
      // Eliminar de Firebase
      await _firestore.collection(_collectionName).doc(consumoId).delete();
      
      // Eliminar de la lista local
      _consumos.removeWhere((c) => c.id == consumoId);
      
      // Guardar en caché
      await _guardarEnCache();
      
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error eliminando consumo: $e');
      _setError('Error al eliminar el consumo');
      _setLoading(false);
      return false;
    }
  }

  // Buscar consumos
  List<Consumo> buscarConsumos(String query) {
    if (query.isEmpty) return _consumos;
    
    final queryLower = query.toLowerCase();
    return _consumos.where((consumo) {
      return consumo.descripcion.toLowerCase().contains(queryLower) ||
             (consumo.proveedor?.toLowerCase().contains(queryLower) ?? false) ||
             consumo.tipo.displayName.toLowerCase().contains(queryLower);
    }).toList();
  }

  // Obtener consumos por rango de fechas
  List<Consumo> getConsumosPorRango(DateTime inicio, DateTime fin) {
    return _consumos.where((consumo) {
      return consumo.fecha.isAfter(inicio.subtract(const Duration(days: 1))) &&
             consumo.fecha.isBefore(fin.add(const Duration(days: 1)));
    }).toList()..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  // Obtener resumen de gastos por mes
  Map<String, double> getGastosPorMes(int year) {
    final gastosMensuales = <String, double>{};
    
    for (int mes = 1; mes <= 12; mes++) {
      final nombreMes = _getNombreMes(mes);
      final consumosMes = _consumos.where((c) => 
        c.fecha.year == year && c.fecha.month == mes).toList();
      
      final gastoMes = consumosMes.fold(0.0, (total, c) => total + c.costoTotal);
      gastosMensuales[nombreMes] = gastoMes;
    }
    
    return gastosMensuales;
  }

  String _getNombreMes(int mes) {
    const meses = [
      '', 'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return meses[mes];
  }

  // Métodos auxiliares
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }
  
  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Limpiar datos
  void limpiar() {
    _consumos.clear();
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}