import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/vehiculo_provider.dart';
import '../../models/vehicle.dart';
import '../../utils/app_theme.dart';
import 'vehiculo_form_screen.dart';
import 'vehiculo_detail_screen.dart';

class VehiculosScreen extends StatefulWidget {
  const VehiculosScreen({super.key});

  @override
  State<VehiculosScreen> createState() => _VehiculosScreenState();
}

class _VehiculosScreenState extends State<VehiculosScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Vehiculo> _vehiculosFiltrados = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarDatos();
    });
  }

  Future<void> _cargarDatos() async {
    final provider = Provider.of<VehiculoProvider>(context, listen: false);
    await provider.cargarVehiculos();
    _actualizarFiltro();
  }

  void _actualizarFiltro() {
    final provider = Provider.of<VehiculoProvider>(context, listen: false);
    if (_searchController.text.isEmpty) {
      _vehiculosFiltrados = provider.vehiculos;
    } else {
      _vehiculosFiltrados = provider.vehiculos.where((vehiculo) {
        final query = _searchController.text.toLowerCase();
        return vehiculo.placa.toLowerCase().contains(query) ||
               vehiculo.marca.toLowerCase().contains(query) ||
               vehiculo.modelo.toLowerCase().contains(query);
      }).toList();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Column(
        children: [
          _buildHeader(),
          _buildStatsCards(),
          _buildSearchBar(),
          Expanded(
            child: _buildVehiculosList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navegarAFormulario(),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Vehículo'),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.8)],
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Icon(Icons.directions_car, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gestión de Vehículos',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Administra tu flota vehicular',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _navegarAFormulario(),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Agregar',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                side: const BorderSide(color: Colors.white, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    return Consumer<VehiculoProvider>(
      builder: (context, provider, child) {
        final stats = provider.estadisticas;
        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total',
                  '${stats['total']}',
                  Icons.directions_car,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Disponibles',
                  '${stats['disponibles']}',
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'En Uso',
                  '${stats['enUso']}',
                  Icons.drive_eta,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Mantenimiento',
                  '${stats['mantenimiento']}',
                  Icons.build,
                  Colors.red,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => _actualizarFiltro(),
        decoration: InputDecoration(
          hintText: 'Buscar por placa, marca o modelo...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _actualizarFiltro();
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey.shade100,
        ),
      ),
    );
  }

  Widget _buildVehiculosList() {
    return Consumer<VehiculoProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  provider.errorMessage!,
                  style: TextStyle(color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _cargarDatos,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (_vehiculosFiltrados.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.directions_car_outlined, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  _searchController.text.isNotEmpty
                      ? 'No se encontraron vehículos'
                      : 'No hay vehículos registrados',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _searchController.text.isNotEmpty
                      ? 'Intenta con otros términos de búsqueda'
                      : 'Agrega tu primer vehículo para comenzar',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _cargarDatos,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _vehiculosFiltrados.length,
            itemBuilder: (context, index) {
              final vehiculo = _vehiculosFiltrados[index];
              return _buildVehiculoCard(vehiculo);
            },
          ),
        );
      },
    );
  }

  Widget _buildVehiculoCard(Vehiculo vehiculo) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: _getEstadoColor(vehiculo.estado).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _getTipoIcon(vehiculo.tipo),
            color: _getEstadoColor(vehiculo.estado),
            size: 28,
          ),
        ),
        title: Text(
          vehiculo.placa,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${vehiculo.marca} ${vehiculo.modelo} (${vehiculo.anio})'),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getEstadoColor(vehiculo.estado).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    vehiculo.estado.displayName,
                    style: TextStyle(
                      color: _getEstadoColor(vehiculo.estado),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${vehiculo.kilometraje.toStringAsFixed(0)} km',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _manejarAccion(value, vehiculo),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'ver',
              child: Row(
                children: [
                  Icon(Icons.visibility, size: 20),
                  SizedBox(width: 8),
                  Text('Ver detalles'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'editar',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'eliminar',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _navegarADetalle(vehiculo),
      ),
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

  void _manejarAccion(String accion, Vehiculo vehiculo) {
    switch (accion) {
      case 'ver':
        _navegarADetalle(vehiculo);
        break;
      case 'editar':
        _navegarAFormulario(vehiculo: vehiculo);
        break;
      case 'eliminar':
        _confirmarEliminacion(vehiculo);
        break;
    }
  }

  void _navegarADetalle(Vehiculo vehiculo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehiculoDetailScreen(vehiculo: vehiculo),
      ),
    );
  }

  void _navegarAFormulario({Vehiculo? vehiculo}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehiculoFormScreen(vehiculo: vehiculo),
      ),
    ).then((_) {
      _cargarDatos();
    });
  }

  void _confirmarEliminacion(Vehiculo vehiculo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar el vehículo ${vehiculo.placa}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider = Provider.of<VehiculoProvider>(context, listen: false);
              final success = await provider.eliminarVehiculo(vehiculo.id);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vehículo eliminado exitosamente')),
                );
                _actualizarFiltro();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(provider.errorMessage ?? 'Error al eliminar')),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}