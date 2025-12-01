import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/conductor.dart';
import '../../providers/conductor_provider.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';
import 'conductor_form_screen.dart';

class ConductorDetailScreen extends StatelessWidget {
  final Conductor conductor;

  const ConductorDetailScreen({super.key, required this.conductor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildEstadoCard(),
                  const SizedBox(height: 16),
                  _buildInformacionPersonal(),
                  const SizedBox(height: 16),
                  _buildInformacionContacto(),
                  const SizedBox(height: 16),
                  _buildInformacionLicencia(),
                  const SizedBox(height: 16),
                  _buildEstadisticas(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navegarAEdicion(context),
        backgroundColor: AppTheme.secondaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit),
        label: const Text('Editar'),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      backgroundColor: AppTheme.secondaryColor,
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          conductor.nombreCompleto,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                offset: Offset(0, 1),
                blurRadius: 3,
                color: Colors.black26,
              ),
            ],
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.secondaryColor,
                AppTheme.secondaryColor.withOpacity(0.8),
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: Text(
                    conductor.nombre[0] + conductor.apellido[0],
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Cédula: ${conductor.cedula}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        PopupMenuButton<String>(
          onSelected: (value) => _manejarAccion(context, value),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'editar',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            PopupMenuItem(
              value: conductor.estado == EstadoConductor.activo ? 'desactivar' : 'activar',
              child: Row(
                children: [
                  Icon(conductor.estado == EstadoConductor.activo ? Icons.pause : Icons.play_arrow),
                  const SizedBox(width: 8),
                  Text(conductor.estado == EstadoConductor.activo ? 'Desactivar' : 'Activar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'eliminar',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEstadoCard() {
    final licenciaVencida = !conductor.licenciaVigente;
    final licenciaVence = conductor.diasVencimientoLicencia <= 30 && conductor.licenciaVigente;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getEstadoColor(conductor.estado).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getEstadoIcon(conductor.estado),
                color: _getEstadoColor(conductor.estado),
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conductor.estado.displayName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _getEstadoColor(conductor.estado),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getDescripcionEstado(conductor.estado),
                    style: const TextStyle(
                      color: AppTheme.textSecondaryColor,
                      fontSize: 14,
                    ),
                  ),
                  if (licenciaVencida || licenciaVence) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: licenciaVencida ? Colors.red.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.warning,
                            size: 16,
                            color: licenciaVencida ? Colors.red : Colors.orange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            licenciaVencida 
                                ? 'Licencia vencida'
                                : 'Licencia vence en ${conductor.diasVencimientoLicencia} días',
                            style: TextStyle(
                              color: licenciaVencida ? Colors.red : Colors.orange,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInformacionPersonal() {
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
            _buildInfoRow(Icons.person, 'Nombre completo', conductor.nombreCompleto),
            _buildInfoRow(Icons.badge, 'Cédula', conductor.cedula),
            _buildInfoRow(Icons.calendar_today, 'Fecha de nacimiento', 
                DateFormat('dd/MM/yyyy').format(conductor.fechaNacimiento)),
            _buildInfoRow(Icons.cake, 'Edad', '${conductor.edad} años'),
            _buildInfoRow(Icons.work, 'Experiencia', '${conductor.experienciaAnios} años'),
          ],
        ),
      ),
    );
  }

  Widget _buildInformacionContacto() {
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
            _buildInfoRow(Icons.phone, 'Teléfono', conductor.telefono),
            _buildInfoRow(Icons.email, 'Email', conductor.email),
            _buildInfoRow(Icons.home, 'Dirección', conductor.direccion),
          ],
        ),
      ),
    );
  }

  Widget _buildInformacionLicencia() {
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
            _buildInfoRow(Icons.credit_card, 'Tipo de licencia', conductor.tipoLicencia.displayName),
            _buildInfoRow(Icons.confirmation_number, 'Número', conductor.numeroLicencia),
            _buildInfoRow(Icons.event, 'Fecha de vencimiento', 
                DateFormat('dd/MM/yyyy').format(conductor.fechaVencimientoLicencia)),
            _buildInfoRow(
              conductor.licenciaVigente ? Icons.check_circle : Icons.cancel,
              'Estado',
              conductor.licenciaVigente ? 'Vigente' : 'Vencida',
              color: conductor.licenciaVigente ? Colors.green : Colors.red,
            ),
            if (conductor.licenciaVigente && conductor.diasVencimientoLicencia <= 90)
              _buildInfoRow(Icons.warning, 'Días para vencer', 
                  '${conductor.diasVencimientoLicencia} días',
                  color: conductor.diasVencimientoLicencia <= 30 ? Colors.red : Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadisticas() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información del Sistema',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.access_time, 'Registrado el', 
                DateFormat('dd/MM/yyyy HH:mm').format(conductor.fechaCreacion)),
            _buildInfoRow(Icons.fingerprint, 'ID del sistema', conductor.id),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: color ?? AppTheme.textSecondaryColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: color ?? AppTheme.textPrimaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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

  IconData _getEstadoIcon(EstadoConductor estado) {
    switch (estado) {
      case EstadoConductor.activo:
        return Icons.check_circle;
      case EstadoConductor.inactivo:
        return Icons.cancel;
      case EstadoConductor.suspendido:
        return Icons.pause_circle;
      case EstadoConductor.vacaciones:
        return Icons.beach_access;
    }
  }

  String _getDescripcionEstado(EstadoConductor estado) {
    switch (estado) {
      case EstadoConductor.activo:
        return 'Conductor disponible para asignaciones';
      case EstadoConductor.inactivo:
        return 'Conductor no disponible';
      case EstadoConductor.suspendido:
        return 'Conductor temporalmente suspendido';
      case EstadoConductor.vacaciones:
        return 'Conductor en período de vacaciones';
    }
  }

  void _manejarAccion(BuildContext context, String accion) {
    switch (accion) {
      case 'editar':
        _navegarAEdicion(context);
        break;
      case 'activar':
      case 'desactivar':
        _cambiarEstado(context);
        break;
      case 'eliminar':
        _confirmarEliminacion(context);
        break;
    }
  }

  void _navegarAEdicion(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConductorFormScreen(conductor: conductor),
      ),
    ).then((_) {
      // Refrescar los datos cuando regrese de la edición
      Provider.of<ConductorProvider>(context, listen: false).cargarConductores();
    });
  }

  void _cambiarEstado(BuildContext context) async {
    final nuevoEstado = conductor.estado == EstadoConductor.activo 
        ? EstadoConductor.inactivo 
        : EstadoConductor.activo;
    
    final conductorActualizado = Conductor.crear(
      id: conductor.id,
      nombre: conductor.nombre,
      apellido: conductor.apellido,
      cedula: conductor.cedula,
      telefono: conductor.telefono,
      email: conductor.email,
      licencia: conductor.numeroLicencia,
      tipoLicencia: conductor.tipoLicencia,
      fechaVencimientoLicencia: conductor.fechaVencimientoLicencia,
      estado: nuevoEstado,
    );

    final provider = Provider.of<ConductorProvider>(context, listen: false);
    final success = await provider.actualizarConductor(conductorActualizado);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Estado actualizado a ${nuevoEstado.displayName}'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context); // Volver a la lista para ver los cambios
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Error al actualizar el estado'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _confirmarEliminacion(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar al conductor ${conductor.nombreCompleto}?\n\nEsta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => _eliminar(context),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _eliminar(BuildContext context) async {
    Navigator.pop(context); // Cerrar diálogo
    
    final provider = Provider.of<ConductorProvider>(context, listen: false);
    final success = await provider.eliminarConductor(conductor.id);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conductor eliminado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context); // Volver a la lista
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Error al eliminar el conductor'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}