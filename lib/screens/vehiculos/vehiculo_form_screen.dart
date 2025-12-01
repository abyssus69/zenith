import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/vehiculo_provider.dart';
import '../../models/vehicle.dart';
import '../../utils/app_theme.dart';

class VehiculoFormScreen extends StatefulWidget {
  final Vehiculo? vehiculo;

  const VehiculoFormScreen({super.key, this.vehiculo});

  @override
  State<VehiculoFormScreen> createState() => _VehiculoFormScreenState();
}

class _VehiculoFormScreenState extends State<VehiculoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _matriculaController = TextEditingController();
  final _marcaController = TextEditingController();
  final _modeloController = TextEditingController();
  final _anoController = TextEditingController();
  final _kilometrajeController = TextEditingController();
  final _colorController = TextEditingController();

  TipoVehiculo _tipo = TipoVehiculo.automovil;
  EstadoVehiculo _estado = EstadoVehiculo.disponible;
  bool _isLoading = false;

  bool get _isEditing => widget.vehiculo != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _cargarDatos();
    }
  }

  void _cargarDatos() {
    final vehiculo = widget.vehiculo!;
    _matriculaController.text = vehiculo.matricula;
    _marcaController.text = vehiculo.marca;
    _modeloController.text = vehiculo.modelo;
    _anoController.text = vehiculo.ano.toString();
    _kilometrajeController.text = vehiculo.kilometraje.toString();
    _colorController.text = vehiculo.color ?? '';
    _tipo = vehiculo.tipo;
    _estado = vehiculo.estado;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Vehículo' : 'Nuevo Vehículo'),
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
            TextFormField(
              controller: _matriculaController,
              decoration: const InputDecoration(
                labelText: 'Matrícula/Placa *',
                prefixIcon: Icon(Icons.badge),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La matrícula es requerida';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _marcaController,
              decoration: const InputDecoration(
                labelText: 'Marca *',
                prefixIcon: Icon(Icons.branding_watermark),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La marca es requerida';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _modeloController,
              decoration: const InputDecoration(
                labelText: 'Modelo *',
                prefixIcon: Icon(Icons.car_repair),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El modelo es requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TipoVehiculo>(
              value: _tipo,
              decoration: const InputDecoration(
                labelText: 'Tipo de vehículo *',
                prefixIcon: Icon(Icons.directions_car),
                border: OutlineInputBorder(),
              ),
              items: TipoVehiculo.values.map((tipo) => DropdownMenuItem(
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
              'Detalles del Vehículo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _anoController,
              decoration: const InputDecoration(
                labelText: 'Año *',
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El año es requerido';
                }
                final ano = int.tryParse(value.trim());
                if (ano == null || ano < 1900 || ano > DateTime.now().year + 1) {
                  return 'Ingrese un año válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _kilometrajeController,
              decoration: const InputDecoration(
                labelText: 'Kilometraje *',
                prefixIcon: Icon(Icons.speed),
                border: OutlineInputBorder(),
                suffixText: 'km',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El kilometraje es requerido';
                }
                final km = double.tryParse(value.trim());
                if (km == null || km < 0) {
                  return 'Ingrese un kilometraje válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(
                labelText: 'Color',
                prefixIcon: Icon(Icons.palette),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<EstadoVehiculo>(
              value: _estado,
              decoration: const InputDecoration(
                labelText: 'Estado *',
                prefixIcon: Icon(Icons.flag),
                border: OutlineInputBorder(),
              ),
              items: EstadoVehiculo.values.map((estado) => DropdownMenuItem(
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

  Color _getEstadoColor(EstadoVehiculo estado) {
    switch (estado) {
      case EstadoVehiculo.disponible:
        return Colors.green;
      case EstadoVehiculo.enUso:
        return Colors.blue;
      case EstadoVehiculo.enMantenimiento:
        return Colors.orange;
      case EstadoVehiculo.fueraDeServicio:
        return Colors.red;
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final vehiculo = Vehiculo.crear(
        id: _isEditing ? widget.vehiculo!.id : '',
        matricula: _matriculaController.text.trim(),
        marca: _marcaController.text.trim(),
        modelo: _modeloController.text.trim(),
        ano: int.parse(_anoController.text.trim()),
        kilometraje: double.parse(_kilometrajeController.text.trim()),
        tipo: _tipo,
        estado: _estado,
        color: _colorController.text.trim().isNotEmpty ? _colorController.text.trim() : null,
      );

      final provider = Provider.of<VehiculoProvider>(context, listen: false);
      bool success;

      if (_isEditing) {
        success = await provider.actualizarVehiculo(vehiculo);
      } else {
        success = await provider.agregarVehiculo(vehiculo);
      }

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing 
                ? 'Vehículo actualizado exitosamente' 
                : 'Vehículo creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        _mostrarError(provider.errorMessage ?? 'Error al guardar el vehículo');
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
    _matriculaController.dispose();
    _marcaController.dispose();
    _modeloController.dispose();
    _anoController.dispose();
    _kilometrajeController.dispose();
    _colorController.dispose();
    super.dispose();
  }
}