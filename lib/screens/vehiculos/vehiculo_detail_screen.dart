import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/vehicle.dart';
import '../../providers/vehiculo_provider.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';
import 'vehiculo_form_screen.dart';

class VehiculoDetailScreen extends StatelessWidget {
  final Vehiculo vehiculo;

  const VehiculoDetailScreen({super.key, required this.vehiculo});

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
                  _buildDetallesTecnicos(),
                  const SizedBox(height: 16),
                  _buildInformacionSistema(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navegarAEdicion(context),
        backgroundColor: AppTheme.primaryColor,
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
      backgroundColor: _getTipoColor(vehiculo.tipo),
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          '${vehiculo.marca} ${vehiculo.modelo}',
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
                _getTipoColor(vehiculo.tipo),
                _getTipoColor(vehiculo.tipo).withOpacity(0.8),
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
                    _getTipoIcon(vehiculo.tipo),
                    size: 48,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  vehiculo.matricula,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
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
            if (vehiculo.estado != EstadoVehiculo.enMantenimiento)
              const PopupMenuItem(
                value: 'mantenimiento',
                child: Row(
                  children: [
                    Icon(Icons.build, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Enviar a mantenimiento'),
                  ],
                ),
              ),
            if (vehiculo.estado == EstadoVehiculo.enMantenimiento)
              const PopupMenuItem(
                value: 'disponible',
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Marcar disponible'),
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
                color: _getEstadoColor(vehiculo.estado).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getEstadoIcon(vehiculo.estado),
                color: _getEstadoColor(vehiculo.estado),
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehiculo.estado.displayName,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _getEstadoColor(vehiculo.estado),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getDescripcionEstado(vehiculo.estado),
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
            _buildInfoRow(Icons.badge, 'Matrícula/Placa', vehiculo.matricula),
            _buildInfoRow(Icons.branding_watermark, 'Marca', vehiculo.marca),
            _buildInfoRow(Icons.car_repair, 'Modelo', vehiculo.modelo),
            _buildInfoRow(Icons.directions_car, 'Tipo', vehiculo.tipo.displayName),
            _buildInfoRow(Icons.calendar_today, 'Año', vehiculo.ano.toString()),
            if (vehiculo.color != null)
              _buildInfoRow(Icons.palette, 'Color', vehiculo.color!),
          ],
        ),
      ),
    );
  }

  Widget _buildDetallesTecnicos() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalles Técnicos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.speed, 'Kilometraje', 
                '${NumberFormat('#,##0').format(vehiculo.kilometraje)} km'),
            if (vehiculo.numeroChasis != null)
              _buildInfoRow(Icons.confirmation_number, 'Número de chasis', vehiculo.numeroChasis!),
            if (vehiculo.numeroMotor != null)
              _buildInfoRow(Icons.engineering, 'Número de motor', vehiculo.numeroMotor!),
            if (vehiculo.capacidadCarga != null)
              _buildInfoRow(Icons.fitness_center, 'Capacidad de carga', 
                  '${vehiculo.capacidadCarga} kg'),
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
            _buildInfoRow(Icons.access_time, 'Registrado el', 
                DateFormat('dd/MM/yyyy HH:mm').format(vehiculo.fechaCreacion)),
            if (vehiculo.fechaCompra != null)
              _buildInfoRow(Icons.shopping_cart, 'Fecha de compra', 
                  DateFormat('dd/MM/yyyy').format(vehiculo.fechaCompra!)),
            if (vehiculo.fechaVencimientoSeguro != null)
              _buildInfoRow(Icons.security, 'Vencimiento del seguro', 
                  DateFormat('dd/MM/yyyy').format(vehiculo.fechaVencimientoSeguro!),
                  color: vehiculo.fechaVencimientoSeguro!.isBefore(DateTime.now().add(const Duration(days: 30))) 
                      ? Colors.red : null),
            if (vehiculo.fechaVencimientoTecnomecanica != null)
              _buildInfoRow(Icons.verified, 'Vencimiento tecnomecánica', 
                  DateFormat('dd/MM/yyyy').format(vehiculo.fechaVencimientoTecnomecanica!),
                  color: vehiculo.fechaVencimientoTecnomecanica!.isBefore(DateTime.now().add(const Duration(days: 30))) 
                      ? Colors.red : null),
            _buildInfoRow(Icons.fingerprint, 'ID del sistema', vehiculo.id),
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

  Color _getTipoColor(TipoVehiculo tipo) {
    switch (tipo) {
      case TipoVehiculo.camion:
        return Colors.orange;
      case TipoVehiculo.furgoneta:
        return Colors.blue;
      case TipoVehiculo.automovil:
        return Colors.green;
      case TipoVehiculo.motocicleta:
        return Colors.purple;
    }
  }

  IconData _getTipoIcon(TipoVehiculo tipo) {
    switch (tipo) {
      case TipoVehiculo.camion:
        return Icons.local_shipping;
      case TipoVehiculo.furgoneta:
        return Icons.airport_shuttle;
      case TipoVehiculo.automovil:
        return Icons.directions_car;
      case TipoVehiculo.motocicleta:
        return Icons.two_wheeler;
    }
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

  IconData _getEstadoIcon(EstadoVehiculo estado) {
    switch (estado) {
      case EstadoVehiculo.disponible:
        return Icons.check_circle;
      case EstadoVehiculo.enUso:
        return Icons.directions;
      case EstadoVehiculo.enMantenimiento:
        return Icons.build;
      case EstadoVehiculo.fueraDeServicio:
        return Icons.error;
    }
  }

  String _getDescripcionEstado(EstadoVehiculo estado) {
    switch (estado) {
      case EstadoVehiculo.disponible:
        return 'Vehículo disponible para asignación';
      case EstadoVehiculo.enUso:
        return 'Vehículo actualmente en uso';
      case EstadoVehiculo.enMantenimiento:
        return 'Vehículo en proceso de mantenimiento';
      case EstadoVehiculo.fueraDeServicio:
        return 'Vehículo fuera de servicio';
    }
  }

  void _manejarAccion(BuildContext context, String accion) {
    switch (accion) {
      case 'editar':
        _navegarAEdicion(context);
        break;
      case 'mantenimiento':
        _cambiarEstado(context, EstadoVehiculo.enMantenimiento);
        break;
      case 'disponible':
        _cambiarEstado(context, EstadoVehiculo.disponible);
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
        builder: (context) => VehiculoFormScreen(vehiculo: vehiculo),
      ),
    ).then((_) {
      // Los datos se actualizan automáticamente por el listener en VehiculoProvider
    });
  }

  void _cambiarEstado(BuildContext context, EstadoVehiculo nuevoEstado) async {
    final vehiculoActualizado = vehiculo.copyWith(estado: nuevoEstado);

    final provider = Provider.of<VehiculoProvider>(context, listen: false);
    final success = await provider.actualizarVehiculo(vehiculoActualizado);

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
        content: Text('¿Estás seguro de que deseas eliminar el vehículo ${vehiculo.marca} ${vehiculo.modelo} (${vehiculo.matricula})?\n\nEsta acción no se puede deshacer.'),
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
    
    final provider = Provider.of<VehiculoProvider>(context, listen: false);
    final success = await provider.eliminarVehiculo(vehiculo.id);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vehículo eliminado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context); // Volver a la lista
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Error al eliminar el vehículo'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}