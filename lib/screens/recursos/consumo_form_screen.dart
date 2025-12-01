import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/consumo.dart';
import '../../providers/consumo_provider.dart';
import '../../providers/vehiculo_provider.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';

class ConsumoFormScreen extends StatefulWidget {
  final Consumo? consumo; // null para crear, consumo para editar
  
  const ConsumoFormScreen({super.key, this.consumo});

  @override
  State<ConsumoFormScreen> createState() => _ConsumoFormScreenState();
}

class _ConsumoFormScreenState extends State<ConsumoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _cantidadController = TextEditingController();
  final _unidadController = TextEditingController();
  final _costoUnitarioController = TextEditingController();
  final _proveedorController = TextEditingController();
  final _observacionesController = TextEditingController();
  
  String? _vehiculoIdSeleccionado;
  TipoConsumo _tipoSeleccionado = TipoConsumo.combustible;
  DateTime _fechaSeleccionada = DateTime.now();
  double _costoTotal = 0.0;

  bool get _esEdicion => widget.consumo != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      _cargarDatosExistentes();
    }
    
    // Listeners para calcular costo total automáticamente
    _cantidadController.addListener(_calcularCostoTotal);
    _costoUnitarioController.addListener(_calcularCostoTotal);
  }

  void _cargarDatosExistentes() {
    final consumo = widget.consumo!;
    _descripcionController.text = consumo.descripcion;
    _cantidadController.text = consumo.cantidad.toString();
    _unidadController.text = consumo.unidad;
    _costoUnitarioController.text = consumo.costoUnitario.toString();
    _proveedorController.text = consumo.proveedor ?? '';
    _observacionesController.text = consumo.observaciones ?? '';
    _vehiculoIdSeleccionado = consumo.vehiculoId;
    _tipoSeleccionado = consumo.tipo;
    _fechaSeleccionada = consumo.fecha;
    _costoTotal = consumo.costoTotal;
  }

  void _calcularCostoTotal() {
    final cantidad = double.tryParse(_cantidadController.text) ?? 0;
    final costoUnitario = double.tryParse(_costoUnitarioController.text) ?? 0;
    
    setState(() {
      _costoTotal = cantidad * costoUnitario;
    });
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _cantidadController.dispose();
    _unidadController.dispose();
    _costoUnitarioController.dispose();
    _proveedorController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Consumo' : 'Nuevo Consumo'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<ConsumoProvider>(
        builder: (context, consumoProvider, _) {
          return Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTipoSelector(),
                        const SizedBox(height: 16),
                        _buildVehiculoSelector(),
                        const SizedBox(height: 16),
                        _buildDescripcionField(),
                        const SizedBox(height: 16),
                        _buildCantidadYUnidadFields(),
                        const SizedBox(height: 16),
                        _buildCostoFields(),
                        const SizedBox(height: 16),
                        _buildFechaSelector(),
                        const SizedBox(height: 16),
                        _buildProveedorField(),
                        const SizedBox(height: 16),
                        _buildObservacionesField(),
                        const SizedBox(height: 24),
                        _buildCostoTotalCard(),
                      ],
                    ),
                  ),
                ),
                _buildBottomBar(consumoProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTipoSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tipo de Consumo *',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: DropdownButtonFormField<TipoConsumo>(
            value: _tipoSeleccionado,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: TipoConsumo.values.map((tipo) {
              return DropdownMenuItem(
                value: tipo,
                child: Row(
                  children: [
                    _getTipoIcon(tipo),
                    const SizedBox(width: 12),
                    Text(tipo.displayName),
                  ],
                ),
              );
            }).toList(),
            onChanged: (tipo) {
              if (tipo != null) {
                setState(() {
                  _tipoSeleccionado = tipo;
                  _actualizarUnidadSegunTipo();
                });
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVehiculoSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Vehículo *',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Consumer<VehiculoProvider>(
          builder: (context, vehiculoProvider, _) {
            final vehiculos = vehiculoProvider.vehiculos;
            
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: DropdownButtonFormField<String>(
                value: _vehiculoIdSeleccionado,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  hintText: 'Selecciona un vehículo',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Debe seleccionar un vehículo';
                  }
                  return null;
                },
                items: vehiculos.map((vehiculo) {
                  return DropdownMenuItem(
                    value: vehiculo.id,
                    child: Text('${vehiculo.marca} ${vehiculo.modelo} - ${vehiculo.placa}'),
                  );
                }).toList(),
                onChanged: (vehiculoId) {
                  setState(() {
                    _vehiculoIdSeleccionado = vehiculoId;
                  });
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDescripcionField() {
    return TextFormField(
      controller: _descripcionController,
      decoration: InputDecoration(
        labelText: 'Descripción *',
        hintText: 'Ej: Gasolina Premium, Filtro de aceite...',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.borderColor),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'La descripción es requerida';
        }
        return null;
      },
    );
  }

  Widget _buildCantidadYUnidadFields() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: _cantidadController,
            decoration: InputDecoration(
              labelText: 'Cantidad *',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppTheme.borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppTheme.borderColor),
              ),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Requerido';
              }
              final cantidad = double.tryParse(value);
              if (cantidad == null || cantidad <= 0) {
                return 'Cantidad inválida';
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 1,
          child: TextFormField(
            controller: _unidadController,
            decoration: InputDecoration(
              labelText: 'Unidad *',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppTheme.borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppTheme.borderColor),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Requerido';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCostoFields() {
    return TextFormField(
      controller: _costoUnitarioController,
      decoration: InputDecoration(
        labelText: 'Costo Unitario *',
        prefixText: '\$ ',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.borderColor),
        ),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'El costo unitario es requerido';
        }
        final costo = double.tryParse(value);
        if (costo == null || costo < 0) {
          return 'Costo inválido';
        }
        return null;
      },
    );
  }

  Widget _buildFechaSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fecha *',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _seleccionarFecha,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: AppTheme.primaryColor),
                const SizedBox(width: 12),
                Text(
                  DateFormat('dd/MM/yyyy').format(_fechaSeleccionada),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProveedorField() {
    return TextFormField(
      controller: _proveedorController,
      decoration: InputDecoration(
        labelText: 'Proveedor',
        hintText: 'Nombre del proveedor',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.borderColor),
        ),
      ),
    );
  }

  Widget _buildObservacionesField() {
    return TextFormField(
      controller: _observacionesController,
      decoration: InputDecoration(
        labelText: 'Observaciones',
        hintText: 'Notas adicionales...',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.borderColor),
        ),
      ),
      maxLines: 3,
    );
  }

  Widget _buildCostoTotalCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Costo Total:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '\$ ${NumberFormat('#,##0.00').format(_costoTotal)}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(ConsumoProvider consumoProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: consumoProvider.isLoading ? null : _cancelar,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: AppTheme.borderColor),
              ),
              child: const Text('Cancelar'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: consumoProvider.isLoading ? null : _guardar,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: consumoProvider.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(_esEdicion ? 'Actualizar' : 'Guardar'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    
    if (fecha != null) {
      setState(() {
        _fechaSeleccionada = fecha;
      });
    }
  }

  void _actualizarUnidadSegunTipo() {
    switch (_tipoSeleccionado) {
      case TipoConsumo.combustible:
        _unidadController.text = 'litros';
        break;
      case TipoConsumo.repuestos:
        _unidadController.text = 'unidades';
        break;
      case TipoConsumo.mantenimiento:
        _unidadController.text = 'horas';
        break;
      case TipoConsumo.otros:
        _unidadController.text = '';
        break;
    }
  }

  Widget _getTipoIcon(TipoConsumo tipo) {
    switch (tipo) {
      case TipoConsumo.combustible:
        return const Icon(Icons.local_gas_station, color: AppTheme.primaryColor);
      case TipoConsumo.repuestos:
        return const Icon(Icons.build, color: Colors.orange);
      case TipoConsumo.mantenimiento:
        return const Icon(Icons.settings, color: Colors.green);
      case TipoConsumo.otros:
        return const Icon(Icons.more_horiz, color: Colors.grey);
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final consumoProvider = Provider.of<ConsumoProvider>(context, listen: false);
    
    final consumo = _esEdicion 
        ? widget.consumo!.copyWith(
            vehiculoId: _vehiculoIdSeleccionado!,
            tipo: _tipoSeleccionado,
            descripcion: _descripcionController.text.trim(),
            cantidad: double.parse(_cantidadController.text),
            unidad: _unidadController.text.trim(),
            costoUnitario: double.parse(_costoUnitarioController.text),
            costoTotal: _costoTotal,
            fecha: _fechaSeleccionada,
            proveedor: _proveedorController.text.trim().isEmpty 
                ? null : _proveedorController.text.trim(),
            observaciones: _observacionesController.text.trim().isEmpty 
                ? null : _observacionesController.text.trim(),
            fechaActualizacion: DateTime.now(),
          )
        : Consumo.crear(
            id: const Uuid().v4(),
            vehiculoId: _vehiculoIdSeleccionado!,
            tipo: _tipoSeleccionado,
            descripcion: _descripcionController.text.trim(),
            cantidad: double.parse(_cantidadController.text),
            unidad: _unidadController.text.trim(),
            costoUnitario: double.parse(_costoUnitarioController.text),
            fecha: _fechaSeleccionada,
            proveedor: _proveedorController.text.trim().isEmpty 
                ? null : _proveedorController.text.trim(),
            observaciones: _observacionesController.text.trim().isEmpty 
                ? null : _observacionesController.text.trim(),
          );

    final exito = _esEdicion 
        ? await consumoProvider.actualizarConsumo(consumo)
        : await consumoProvider.agregarConsumo(consumo);

    if (!mounted) return;

    if (exito) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_esEdicion 
              ? 'Consumo actualizado exitosamente' 
              : 'Consumo agregado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(consumoProvider.errorMessage ?? 'Error al guardar'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _cancelar() {
    Navigator.of(context).pop(false);
  }
}