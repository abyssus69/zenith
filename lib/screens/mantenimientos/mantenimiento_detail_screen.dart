import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/mantenimiento.dart';
import '../../providers/mantenimiento_provider.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';
import 'mantenimiento_form_screen.dart';

class MantenimientoDetailScreen extends StatelessWidget {
  final Mantenimiento mantenimiento;

  const MantenimientoDetailScreen({super.key, required this.mantenimiento});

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
                  _buildInformacionBasica(),
                  const SizedBox(height: 16),
                  _buildDetallesServicio(),
                  const SizedBox(height: 16),
                  _buildProgramacion(),
                  const SizedBox(height: 16),
                  _buildInformacionSistema(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (mantenimiento.estado == EstadoMantenimiento.programado)
            FloatingActionButton(
              heroTag: "iniciar",
              onPressed: () => _cambiarEstado(context, EstadoMantenimiento.enProgreso),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              child: const Icon(Icons.play_arrow),
            ),
          if (mantenimiento.estado == EstadoMantenimiento.enProgreso) ...[
            const SizedBox(height: 12),
            FloatingActionButton(
              heroTag: "completar",
              onPressed: () => _cambiarEstado(context, EstadoMantenimiento.completado),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              child: const Icon(Icons.check),
            ),
          ],
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: "editar",
            onPressed: () => _navegarAEdicion(context),
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.edit),
            label: const Text('Editar'),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      backgroundColor: _getTipoColor(mantenimiento.tipo),
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          mantenimiento.descripcion,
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
                _getTipoColor(mantenimiento.tipo),
                _getTipoColor(mantenimiento.tipo).withOpacity(0.8),
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    _getTipoIcon(mantenimiento.tipo),
                    size: 48,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  mantenimiento.tipo.displayName,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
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
            if (mantenimiento.estado == EstadoMantenimiento.programado)
              const PopupMenuItem(
                value: 'iniciar',
                child: Row(
                  children: [
                    Icon(Icons.play_arrow, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Iniciar'),
                  ],
                ),
              ),
            if (mantenimiento.estado == EstadoMantenimiento.enProgreso)
              const PopupMenuItem(
                value: 'completar',
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Completar'),
                  ],
                ),
              ),
            if (mantenimiento.estado != EstadoMantenimiento.cancelado)
              const PopupMenuItem(
                value: 'cancelar',
                child: Row(
                  children: [
                    Icon(Icons.cancel, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Cancelar'),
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
    final esPrioritario = mantenimiento.esPrioritario;
    final estaVencido = mantenimiento.fechaProgramada.isBefore(DateTime.now()) &&
                       mantenimiento.estado == EstadoMantenimiento.programado;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getEstadoColor(mantenimiento.estado).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getEstadoIcon(mantenimiento.estado),
                    color: _getEstadoColor(mantenimiento.estado),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mantenimiento.estado.displayName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _getEstadoColor(mantenimiento.estado),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getDescripcionEstado(mantenimiento.estado),
                        style: const TextStyle(
                          color: AppTheme.textSecondaryColor,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (esPrioritario || estaVencido) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (esPrioritario) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.priority_high, size: 16, color: Colors.red),
                          SizedBox(width: 4),
                          Text(
                            'PRIORITARIO',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (esPrioritario && estaVencido) const SizedBox(width: 8),
                  if (estaVencido) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.schedule, size: 16, color: Colors.red),
                          SizedBox(width: 4),
                          Text(
                            'VENCIDO',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInformacionBasica() {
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
            _buildInfoRow(Icons.directions_car, 'Vehículo', mantenimiento.vehiculoId),
            _buildInfoRow(Icons.build, 'Tipo', mantenimiento.tipo.displayName),
            _buildInfoRow(Icons.description, 'Descripción', mantenimiento.descripcion),
            if (mantenimiento.observaciones.isNotEmpty)
              _buildInfoRow(Icons.notes, 'Observaciones', mantenimiento.observaciones.join('\n')),
          ],
        ),
      ),
    );
  }

  Widget _buildDetallesServicio() {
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
            _buildInfoRow(Icons.business, 'Taller/Proveedor', mantenimiento.taller),
            if (mantenimiento.costo > 0)
              _buildInfoRow(Icons.attach_money, 'Costo', 
                  '\$${NumberFormat('#,##0').format(mantenimiento.costo)}',
                  color: Colors.green),
            if (mantenimiento.kilometraje > 0)
              _buildInfoRow(Icons.speed, 'Kilometraje', 
                  '${NumberFormat('#,##0').format(mantenimiento.kilometraje)} km'),
          ],
        ),
      ),
    );
  }

  Widget _buildProgramacion() {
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
            _buildInfoRow(Icons.calendar_today, 'Fecha programada', 
                DateFormat('dd/MM/yyyy').format(mantenimiento.fechaProgramada)),
            if (mantenimiento.fechaInicio != null)
              _buildInfoRow(Icons.play_arrow, 'Fecha de inicio', 
                  DateFormat('dd/MM/yyyy').format(mantenimiento.fechaInicio!),
                  color: Colors.blue),
            if (mantenimiento.fechaCompletado != null)
              _buildInfoRow(Icons.check_circle, 'Fecha de completado', 
                  DateFormat('dd/MM/yyyy').format(mantenimiento.fechaCompletado!),
                  color: Colors.green),
            if (mantenimiento.fechaInicio != null && mantenimiento.fechaCompletado != null)
              _buildInfoRow(Icons.timer, 'Duración', 
                  '${mantenimiento.fechaCompletado!.difference(mantenimiento.fechaInicio!).inDays} días',
                  color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildInformacionSistema() {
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
            _buildInfoRow(Icons.access_time, 'Creado el', 
                DateFormat('dd/MM/yyyy HH:mm').format(mantenimiento.fechaCreacion)),
            _buildInfoRow(Icons.fingerprint, 'ID del sistema', mantenimiento.id),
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

  Color _getTipoColor(TipoMantenimiento tipo) {
    switch (tipo) {
      case TipoMantenimiento.preventivo:
        return Colors.blue;
      case TipoMantenimiento.correctivo:
        return Colors.red;
      case TipoMantenimiento.predictivo:
        return Colors.purple;
      case TipoMantenimiento.rutinario:
        return Colors.green;
    }
  }

  IconData _getTipoIcon(TipoMantenimiento tipo) {
    switch (tipo) {
      case TipoMantenimiento.preventivo:
        return Icons.schedule;
      case TipoMantenimiento.correctivo:
        return Icons.build;
      case TipoMantenimiento.predictivo:
        return Icons.analytics;
      case TipoMantenimiento.rutinario:
        return Icons.refresh;
    }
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

  IconData _getEstadoIcon(EstadoMantenimiento estado) {
    switch (estado) {
      case EstadoMantenimiento.programado:
        return Icons.schedule;
      case EstadoMantenimiento.enProgreso:
        return Icons.pending;
      case EstadoMantenimiento.completado:
        return Icons.check_circle;
      case EstadoMantenimiento.cancelado:
        return Icons.cancel;
    }
  }

  String _getDescripcionEstado(EstadoMantenimiento estado) {
    switch (estado) {
      case EstadoMantenimiento.programado:
        return 'Mantenimiento programado para una fecha futura';
      case EstadoMantenimiento.enProgreso:
        return 'Mantenimiento actualmente en ejecución';
      case EstadoMantenimiento.completado:
        return 'Mantenimiento finalizado exitosamente';
      case EstadoMantenimiento.cancelado:
        return 'Mantenimiento cancelado';
    }
  }

  void _manejarAccion(BuildContext context, String accion) {
    switch (accion) {
      case 'editar':
        _navegarAEdicion(context);
        break;
      case 'iniciar':
        _cambiarEstado(context, EstadoMantenimiento.enProgreso);
        break;
      case 'completar':
        _cambiarEstado(context, EstadoMantenimiento.completado);
        break;
      case 'cancelar':
        _cambiarEstado(context, EstadoMantenimiento.cancelado);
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
        builder: (context) => MantenimientoFormScreen(mantenimiento: mantenimiento),
      ),
    ).then((_) {
      // Refrescar los datos cuando regrese de la edición
      Provider.of<MantenimientoProvider>(context, listen: false).cargarMantenimientos();
    });
  }

  void _cambiarEstado(BuildContext context, EstadoMantenimiento nuevoEstado) async {
    final provider = Provider.of<MantenimientoProvider>(context, listen: false);
    final success = await provider.actualizarEstado(mantenimiento.id, nuevoEstado);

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
        content: const Text('¿Estás seguro de que deseas eliminar este mantenimiento?\n\nEsta acción no se puede deshacer.'),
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
    
    final provider = Provider.of<MantenimientoProvider>(context, listen: false);
    final success = await provider.eliminarMantenimiento(mantenimiento.id);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mantenimiento eliminado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context); // Volver a la lista
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Error al eliminar el mantenimiento'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}