import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/conductor_provider.dart';
import '../../models/conductor.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';

class ConductorFormScreen extends StatefulWidget {
  final Conductor? conductor;

  const ConductorFormScreen({super.key, this.conductor});

  @override
  State<ConductorFormScreen> createState() => _ConductorFormScreenState();
}

class _ConductorFormScreenState extends State<ConductorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _cedulaController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _emailController = TextEditingController();
  final _direccionController = TextEditingController();
  final _numeroLicenciaController = TextEditingController();
  final _experienciaController = TextEditingController();

  DateTime? _fechaNacimiento;
  DateTime? _fechaVencimientoLicencia;
  TipoLicencia _tipoLicencia = TipoLicencia.b1;
  EstadoConductor _estado = EstadoConductor.activo;
  bool _isLoading = false;

  bool get _isEditing => widget.conductor != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _cargarDatos();
    }
  }

  void _cargarDatos() {
    final conductor = widget.conductor!;
    _nombreController.text = conductor.nombre;
    _apellidoController.text = conductor.apellido;
    _cedulaController.text = conductor.cedula;
    _telefonoController.text = conductor.telefono;
    _emailController.text = conductor.email;
    _direccionController.text = conductor.direccion;
    _numeroLicenciaController.text = conductor.numeroLicencia;
    _experienciaController.text = conductor.experienciaAnios.toString();
    _fechaNacimiento = conductor.fechaNacimiento;
    _fechaVencimientoLicencia = conductor.fechaVencimientoLicencia;
    _tipoLicencia = conductor.tipoLicencia;
    _estado = conductor.estado;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Conductor' : 'Nuevo Conductor'),
        backgroundColor: AppTheme.secondaryColor,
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
              _buildSeccionPersonal(),
              const SizedBox(height: 24),
              _buildSeccionContacto(),
              const SizedBox(height: 24),
              _buildSeccionLicencia(),
              const SizedBox(height: 24),
              _buildSeccionEstado(),
              const SizedBox(height: 32),
              _buildBotones(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeccionPersonal() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información Personal',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nombreController,
              decoration: const InputDecoration(
                labelText: 'Nombre *',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El nombre es requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _apellidoController,
              decoration: const InputDecoration(
                labelText: 'Apellido *',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El apellido es requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cedulaController,
              decoration: const InputDecoration(
                labelText: 'Cédula *',
                prefixIcon: Icon(Icons.badge),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La cédula es requerida';
                }
                if (value.trim().length < 6) {
                  return 'La cédula debe tener al menos 6 dígitos';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => _seleccionarFecha(context, esFechaNacimiento: true),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Fecha de Nacimiento *',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  _fechaNacimiento != null
                      ? DateFormat('dd/MM/yyyy').format(_fechaNacimiento!)
                      : 'Seleccionar fecha',
                  style: TextStyle(
                    color: _fechaNacimiento != null ? Colors.black : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _experienciaController,
              decoration: const InputDecoration(
                labelText: 'Años de Experiencia *',
                prefixIcon: Icon(Icons.work),
                border: OutlineInputBorder(),
                suffixText: 'años',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La experiencia es requerida';
                }
                final experiencia = int.tryParse(value.trim());
                if (experiencia == null || experiencia < 0) {
                  return 'Ingrese un número válido';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionContacto() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información de Contacto',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _telefonoController,
              decoration: const InputDecoration(
                labelText: 'Teléfono *',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El teléfono es requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email *',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El email es requerido';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                  return 'Ingrese un email válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _direccionController,
              decoration: const InputDecoration(
                labelText: 'Dirección *',
                prefixIcon: Icon(Icons.home),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La dirección es requerida';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionLicencia() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información de Licencia',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TipoLicencia>(
              value: _tipoLicencia,
              decoration: const InputDecoration(
                labelText: 'Tipo de Licencia *',
                prefixIcon: Icon(Icons.credit_card),
                border: OutlineInputBorder(),
              ),
              items: TipoLicencia.values.map((tipo) => DropdownMenuItem(
                value: tipo,
                child: Text(tipo.displayName),
              )).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _tipoLicencia = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _numeroLicenciaController,
              decoration: const InputDecoration(
                labelText: 'Número de Licencia *',
                prefixIcon: Icon(Icons.confirmation_number),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El número de licencia es requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => _seleccionarFecha(context, esFechaNacimiento: false),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Fecha de Vencimiento *',
                  prefixIcon: Icon(Icons.event),
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  _fechaVencimientoLicencia != null
                      ? DateFormat('dd/MM/yyyy').format(_fechaVencimientoLicencia!)
                      : 'Seleccionar fecha',
                  style: TextStyle(
                    color: _fechaVencimientoLicencia != null ? Colors.black : Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionEstado() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estado del Conductor',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<EstadoConductor>(
              value: _estado,
              decoration: const InputDecoration(
                labelText: 'Estado *',
                prefixIcon: Icon(Icons.toggle_on),
                border: OutlineInputBorder(),
              ),
              items: EstadoConductor.values.map((estado) => DropdownMenuItem(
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
              backgroundColor: AppTheme.secondaryColor,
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

  Color _getEstadoColor(EstadoConductor estado) {
    switch (estado) {
      case EstadoConductor.activo:
        return Colors.green;
      case EstadoConductor.inactivo:
        return Colors.red;
      case EstadoConductor.suspendido:
        return Colors.orange;
      case EstadoConductor.vacaciones:
        return Colors.blue;
    }
  }

  Future<void> _seleccionarFecha(BuildContext context, {required bool esFechaNacimiento}) async {
    final fechaInicial = esFechaNacimiento ? _fechaNacimiento : _fechaVencimientoLicencia;
    final fechaMinima = esFechaNacimiento 
        ? DateTime(1950) 
        : DateTime.now();
    final fechaMaxima = esFechaNacimiento 
        ? DateTime.now().subtract(const Duration(days: 6570)) // 18 años
        : DateTime.now().add(const Duration(days: 3650)); // 10 años

    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaInicial ?? (esFechaNacimiento ? DateTime(1990) : DateTime.now()),
      firstDate: fechaMinima,
      lastDate: fechaMaxima,
      locale: const Locale('es'),
      helpText: esFechaNacimiento ? 'Seleccionar fecha de nacimiento' : 'Seleccionar fecha de vencimiento',
    );

    if (fecha != null) {
      setState(() {
        if (esFechaNacimiento) {
          _fechaNacimiento = fecha;
        } else {
          _fechaVencimientoLicencia = fecha;
        }
      });
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_fechaNacimiento == null) {
      _mostrarError('La fecha de nacimiento es requerida');
      return;
    }

    if (_fechaVencimientoLicencia == null) {
      _mostrarError('La fecha de vencimiento de licencia es requerida');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final conductor = Conductor.crear(
        id: _isEditing ? widget.conductor!.id : '',
        nombre: _nombreController.text.trim(),
        apellido: _apellidoController.text.trim(),
        cedula: _cedulaController.text.trim(),
        telefono: _telefonoController.text.trim(),
        email: _emailController.text.trim(),
        licencia: _numeroLicenciaController.text.trim(),
        tipoLicencia: _tipoLicencia,
        fechaVencimientoLicencia: _fechaVencimientoLicencia!,
        estado: _estado,
      );

      final provider = Provider.of<ConductorProvider>(context, listen: false);
      bool success;

      if (_isEditing) {
        success = await provider.actualizarConductor(conductor);
      } else {
        success = await provider.crearConductor(conductor);
      }

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing 
                ? 'Conductor actualizado exitosamente' 
                : 'Conductor creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        _mostrarError(provider.errorMessage ?? 'Error al guardar el conductor');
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
    _nombreController.dispose();
    _apellidoController.dispose();
    _cedulaController.dispose();
    _telefonoController.dispose();
    _emailController.dispose();
    _direccionController.dispose();
    _numeroLicenciaController.dispose();
    _experienciaController.dispose();
    super.dispose();
  }
}