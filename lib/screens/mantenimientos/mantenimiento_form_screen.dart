import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mantenimiento_provider.dart';
import '../../providers/vehiculo_provider.dart';
import '../../models/mantenimiento.dart';
import '../../models/vehicle.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';

class MantenimientoFormScreen extends StatefulWidget {
  final Mantenimiento? mantenimiento;

  const MantenimientoFormScreen({super.key, this.mantenimiento});

  @override
  State<MantenimientoFormScreen> createState() => _MantenimientoFormScreenState();
}

class _MantenimientoFormScreenState extends State<MantenimientoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _tallerController = TextEditingController();
  final _costoController = TextEditingController();
  final _kilometrajeController = TextEditingController();
  final _observacionesController = TextEditingController();

  String? _vehiculoSeleccionado;
  TipoMantenimiento _tipo = TipoMantenimiento.preventivo;
  EstadoMantenimiento _estado = EstadoMantenimiento.programado;
  DateTime? _fechaProgramada;
  DateTime? _fechaInicio;
  DateTime? _fechaCompletado;
  bool _esPrioritario = false;
  bool _isLoading = false;

  List<Vehiculo> _vehiculos = [];

  bool get _isEditing => widget.mantenimiento != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarVehiculos();
      if (_isEditing) {
        _cargarDatos();
      }
    });
  }

  Future<void> _cargarVehiculos() async {
    final vehiculoProvider = Provider.of<VehiculoProvider>(context, listen: false);
    await vehiculoProvider.cargarVehiculos();
    setState(() {
      _vehiculos = vehiculoProvider.vehiculos;
    });
  }

  void _cargarDatos() {
    final mantenimiento = widget.mantenimiento!;
    _descripcionController.text = mantenimiento.descripcion;
    _tallerController.text = mantenimiento.taller;
    _costoController.text = mantenimiento.costoEstimado.toString();
    _kilometrajeController.text = mantenimiento.kilometraje.toString();
    _observacionesController.text = mantenimiento.observaciones.join('\n');
    _vehiculoSeleccionado = mantenimiento.vehiculoId;
    _tipo = mantenimiento.tipo;
    _estado = mantenimiento.estado;
    _fechaProgramada = mantenimiento.fechaProgramada;
    _fechaInicio = mantenimiento.fechaInicio;
    _fechaCompletado = mantenimiento.fechaFinalizacion;
    _esPrioritario = false; // Valor por defecto si no existe en el modelo
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Mantenimiento' : 'Nuevo Mantenimiento'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSeccionBasica(),
              const SizedBox(height: 24),
              _buildSeccionDetalles(),
              const SizedBox(height: 24),
              _buildSeccionFechas(),
              const SizedBox(height: 24),
              _buildSeccionOpciones(),
              const SizedBox(height: 32),
              _buildBotones(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeccionBasica() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información Básica',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _vehiculoSeleccionado,
              decoration: const InputDecoration(
                labelText: 'Vehículo *',
                prefixIcon: Icon(Icons.directions_car),
                border: OutlineInputBorder(),
              ),
              items: _vehiculos.map((vehiculo) => DropdownMenuItem(
                value: vehiculo.id,
                child: Text('${vehiculo.marca} ${vehiculo.modelo} - ${vehiculo.placa}'),
              )).toList(),
              onChanged: (value) {
                setState(() {
                  _vehiculoSeleccionado = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Debe seleccionar un vehículo';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descripcionController,
              decoration: const InputDecoration(
                labelText: 'Descripción del mantenimiento *',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La descripción es requerida';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TipoMantenimiento>(
              value: _tipo,
              decoration: const InputDecoration(
                labelText: 'Tipo de mantenimiento *',
                prefixIcon: Icon(Icons.build),
                border: OutlineInputBorder(),
              ),
              items: TipoMantenimiento.values.map((tipo) => DropdownMenuItem(
                value: tipo,
                child: Text(tipo.displayName),
              )).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _tipo = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<EstadoMantenimiento>(
              value: _estado,
              decoration: const InputDecoration(
                labelText: 'Estado *',
                prefixIcon: Icon(Icons.flag),
                border: OutlineInputBorder(),
              ),
              items: EstadoMantenimiento.values.map((estado) => DropdownMenuItem(
                value: estado,
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getEstadoColor(estado),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(estado.displayName),
                  ],
                ),
              )).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _estado = value;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionDetalles() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalles del Servicio',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tallerController,
              decoration: const InputDecoration(
                labelText: 'Taller/Proveedor *',
                prefixIcon: Icon(Icons.business),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El taller es requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _costoController,
              decoration: const InputDecoration(
                labelText: 'Costo estimado/real',
                prefixIcon: Icon(Icons.attach_money),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final costo = double.tryParse(value.trim());
                  if (costo == null || costo < 0) {
                    return 'Ingrese un costo válido';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _kilometrajeController,
              decoration: const InputDecoration(
                labelText: 'Kilometraje actual',
                prefixIcon: Icon(Icons.speed),
                border: OutlineInputBorder(),
                suffixText: 'km',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final km = int.tryParse(value.trim());
                  if (km == null || km < 0) {
                    return 'Ingrese un kilometraje válido';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _observacionesController,
              decoration: const InputDecoration(
                labelText: 'Observaciones',
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionFechas() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Programación',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => _seleccionarFecha(context, 'programada'),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Fecha programada *',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  _fechaProgramada != null
                      ? DateFormat('dd/MM/yyyy').format(_fechaProgramada!)
                      : 'Seleccionar fecha',
                  style: TextStyle(
                    color: _fechaProgramada != null ? Colors.black : Colors.grey,
                  ),
                ),
              ),
            ),
            if (_estado == EstadoMantenimiento.enProgreso || _estado == EstadoMantenimiento.completado) ...[
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _seleccionarFecha(context, 'inicio'),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha de inicio',
                    prefixIcon: Icon(Icons.play_arrow),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _fechaInicio != null
                        ? DateFormat('dd/MM/yyyy').format(_fechaInicio!)
                        : 'Seleccionar fecha',
                    style: TextStyle(
                      color: _fechaInicio != null ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ),
            ],
            if (_estado == EstadoMantenimiento.completado) ...[
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _seleccionarFecha(context, 'completado'),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fecha de completado',
                    prefixIcon: Icon(Icons.check_circle),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _fechaCompletado != null
                        ? DateFormat('dd/MM/yyyy').format(_fechaCompletado!)
                        : 'Seleccionar fecha',
                    style: TextStyle(
                      color: _fechaCompletado != null ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionOpciones() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Opciones Adicionales',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Mantenimiento prioritario'),
              subtitle: const Text('Marcar como alta prioridad'),
              value: _esPrioritario,
              activeColor: AppTheme.primaryColor,
              onChanged: (value) {
                setState(() {
                  _esPrioritario = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBotones() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Cancelar'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _guardar,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(_isEditing ? 'Actualizar' : 'Guardar'),
          ),
        ),
      ],
    );
  }

  Color _getEstadoColor(EstadoMantenimiento estado) {
    switch (estado) {
      case EstadoMantenimiento.programado:
        return Colors.blue;
      case EstadoMantenimiento.enProgreso:
        return Colors.orange;
      case EstadoMantenimiento.completado:
        return Colors.green;
      case EstadoMantenimiento.cancelado:
        return Colors.red;
    }
  }

  Future<void> _seleccionarFecha(BuildContext context, String tipoFecha) async {
    DateTime? fechaInicial;
    DateTime? fechaMinima;
    DateTime? fechaMaxima;

    switch (tipoFecha) {
      case 'programada':
        fechaInicial = _fechaProgramada ?? DateTime.now();
        fechaMinima = DateTime.now().subtract(const Duration(days: 365));
        fechaMaxima = DateTime.now().add(const Duration(days: 365));
        break;
      case 'inicio':
        fechaInicial = _fechaInicio ?? DateTime.now();
        fechaMinima = _fechaProgramada ?? DateTime.now().subtract(const Duration(days: 30));
        fechaMaxima = DateTime.now().add(const Duration(days: 30));
        break;
      case 'completado':
        fechaInicial = _fechaCompletado ?? DateTime.now();
        fechaMinima = _fechaInicio ?? _fechaProgramada ?? DateTime.now().subtract(const Duration(days: 30));
        fechaMaxima = DateTime.now().add(const Duration(days: 1));
        break;
    }

    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaInicial!,
      firstDate: fechaMinima!,
      lastDate: fechaMaxima!,
      locale: const Locale('es'),
    );

    if (fecha != null) {
      setState(() {
        switch (tipoFecha) {
          case 'programada':
            _fechaProgramada = fecha;
            break;
          case 'inicio':
            _fechaInicio = fecha;
            break;
          case 'completado':
            _fechaCompletado = fecha;
            break;
        }
      });
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_fechaProgramada == null) {
      _mostrarError('La fecha programada es requerida');
      return;
    }

    if (_vehiculoSeleccionado == null) {
      _mostrarError('Debe seleccionar un vehículo');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final mantenimiento = Mantenimiento.crear(
        id: _isEditing ? widget.mantenimiento!.id : '',
        vehiculoId: _vehiculoSeleccionado!,
        tipo: _tipo,
        descripcion: _descripcionController.text.trim(),
        costo: double.tryParse(_costoController.text.trim()) ?? 0.0,
        fechaProgramada: _fechaProgramada!,
        fechaRealizada: _fechaCompletado,
        estado: _estado,
        proveedor: _tallerController.text.trim(),
        kilometrajeAnterior: double.tryParse(_kilometrajeController.text.trim()),
        observaciones: _observacionesController.text.trim().isEmpty 
            ? [] 
            : [_observacionesController.text.trim()],
      );

      final provider = Provider.of<MantenimientoProvider>(context, listen: false);
      bool success;

      if (_isEditing) {
        success = await provider.actualizarMantenimiento(mantenimiento);
      } else {
        success = await provider.crearMantenimiento(mantenimiento);
      }

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing 
                ? 'Mantenimiento actualizado exitosamente' 
                : 'Mantenimiento creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        _mostrarError(provider.errorMessage ?? 'Error al guardar el mantenimiento');
      }
    } catch (e) {
      _mostrarError('Error inesperado: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _tallerController.dispose();
    _costoController.dispose();
    _kilometrajeController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }
}