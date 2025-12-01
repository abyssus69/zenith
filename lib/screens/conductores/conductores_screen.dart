import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/conductor_provider.dart';
import '../../models/conductor.dart';
import '../../utils/app_theme.dart';
import 'conductor_form_screen.dart';
import 'conductor_detail_screen.dart';

class ConductoresScreen extends StatefulWidget {
  const ConductoresScreen({super.key});

  @override
  State<ConductoresScreen> createState() => _ConductoresScreenState();
}

class _ConductoresScreenState extends State<ConductoresScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Conductor> _conductoresFiltrados = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarDatos();
    });
  }

  Future<void> _cargarDatos() async {
    final provider = Provider.of<ConductorProvider>(context, listen: false);
    await provider.cargarConductores();
    _actualizarFiltro();
  }

  void _actualizarFiltro() {
    final provider = Provider.of<ConductorProvider>(context, listen: false);
    if (_searchController.text.isEmpty) {
      _conductoresFiltrados = provider.conductores;
    } else {
      final query = _searchController.text.toLowerCase();
      _conductoresFiltrados = provider.conductores.where((conductor) {
        return conductor.nombre.toLowerCase().contains(query) ||
               conductor.apellido.toLowerCase().contains(query) ||
               conductor.cedula.contains(query) ||
               conductor.email.toLowerCase().contains(query);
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
            child: _buildConductoresList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navegarAFormulario(),
        backgroundColor: AppTheme.secondaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo Conductor'),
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
          colors: [AppTheme.secondaryColor, AppTheme.secondaryColor.withOpacity(0.8)],
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Icon(Icons.people, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gestión de Conductores',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Administra tu equipo de conductores',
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
    return Consumer<ConductorProvider>(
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
                  Icons.people,
                  AppTheme.secondaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Activos',
                  '${stats['activos']}',
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Licencias por vencer',
                  '${stats['licenciasPorVencer']}',
                  Icons.warning,
                  Colors.orange,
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
            textAlign: TextAlign.center,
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
          hintText: 'Buscar por nombre, cédula o email...',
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

  Widget _buildConductoresList() {
    return Consumer<ConductorProvider>(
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

        if (_conductoresFiltrados.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  _searchController.text.isNotEmpty
                      ? 'No se encontraron conductores'
                      : 'No hay conductores registrados',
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
                      : 'Agrega tu primer conductor para comenzar',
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
            itemCount: _conductoresFiltrados.length,
            itemBuilder: (context, index) {
              final conductor = _conductoresFiltrados[index];
              return _buildConductorCard(conductor);
            },
          ),
        );
      },
    );
  }

  Widget _buildConductorCard(Conductor conductor) {
    final licenciaVence = conductor.diasVencimientoLicencia <= 30 && conductor.licenciaVigente;
    final licenciaVencida = !conductor.licenciaVigente;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: _getEstadoColor(conductor.estado).withOpacity(0.1),
          child: Text(
            conductor.nombre[0] + conductor.apellido[0],
            style: TextStyle(
              color: _getEstadoColor(conductor.estado),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          conductor.nombreCompleto,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Cédula: ${conductor.cedula}'),
            Text('Licencia: ${conductor.tipoLicencia.displayName}'),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getEstadoColor(conductor.estado).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    conductor.estado.displayName,
                    style: TextStyle(
                      color: _getEstadoColor(conductor.estado),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (licenciaVencida || licenciaVence) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: licenciaVencida ? Colors.red.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      licenciaVencida ? 'Licencia vencida' : 'Por vencer',
                      style: TextStyle(
                        color: licenciaVencida ? Colors.red : Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _manejarAccion(value, conductor),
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
        onTap: () => _navegarADetalle(conductor),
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

  void _manejarAccion(String accion, Conductor conductor) {
    switch (accion) {
      case 'ver':
        _navegarADetalle(conductor);
        break;
      case 'editar':
        _navegarAFormulario(conductor: conductor);
        break;
      case 'eliminar':
        _confirmarEliminacion(conductor);
        break;
    }
  }

  void _navegarADetalle(Conductor conductor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConductorDetailScreen(conductor: conductor),
      ),
    );
  }

  void _navegarAFormulario({Conductor? conductor}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConductorFormScreen(conductor: conductor),
      ),
    ).then((_) {
      _cargarDatos();
    });
  }

  void _confirmarEliminacion(Conductor conductor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar al conductor ${conductor.nombreCompleto}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider = Provider.of<ConductorProvider>(context, listen: false);
              final success = await provider.eliminarConductor(conductor.id);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Conductor eliminado exitosamente')),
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