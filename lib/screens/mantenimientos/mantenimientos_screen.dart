import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mantenimiento_provider.dart';
import '../../models/mantenimiento.dart';
import '../../utils/app_theme.dart';
import 'mantenimiento_form_screen.dart';
import 'mantenimiento_detail_screen.dart';
import 'package:intl/intl.dart';

class MantenimientosScreen extends StatefulWidget {
  const MantenimientosScreen({super.key});

  @override
  State<MantenimientosScreen> createState() => _MantenimientosScreenState();
}

class _MantenimientosScreenState extends State<MantenimientosScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Mantenimiento> _mantenimientosFiltrados = [];
  TipoMantenimiento? _filtroTipo;
  EstadoMantenimiento? _filtroEstado;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarDatos();
    });
  }

  Future<void> _cargarDatos() async {
    final provider = Provider.of<MantenimientoProvider>(context, listen: false);
    await provider.cargarMantenimientos();
    _actualizarFiltro();
  }

  void _actualizarFiltro() {
    final provider = Provider.of<MantenimientoProvider>(context, listen: false);
    _mantenimientosFiltrados = provider.mantenimientos;

    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      _mantenimientosFiltrados = _mantenimientosFiltrados.where((mantenimiento) {
        return mantenimiento.descripcion.toLowerCase().contains(query) ||
               mantenimiento.vehiculoId.toLowerCase().contains(query) ||
               mantenimiento.taller.toLowerCase().contains(query);
      }).toList();
    }

    if (_filtroTipo != null) {
      _mantenimientosFiltrados = _mantenimientosFiltrados
          .where((m) => m.tipo == _filtroTipo)
          .toList();
    }

    if (_filtroEstado != null) {
      _mantenimientosFiltrados = _mantenimientosFiltrados
          .where((m) => m.estado == _filtroEstado)
          .toList();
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
          _buildFilters(),
          _buildSearchBar(),
          Expanded(
            child: _buildMantenimientosList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navegarAFormulario(),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.build),
        label: const Text('Nuevo Mantenimiento'),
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
            Icon(Icons.build, color: Colors.white, size: 28),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gestión de Mantenimientos',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Programa y controla el mantenimiento de tu flota',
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
    return Consumer<MantenimientoProvider>(
      builder: (context, provider, child) {
        final stats = provider.estadisticas;
        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Programados',
                  '${stats['programados']}',
                  Icons.schedule,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'En progreso',
                  '${stats['enProgreso']}',
                  Icons.pending,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Completados',
                  '${stats['completados']}',
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Vencidos',
                  '${stats['vencidos']}',
                  Icons.warning,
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
      padding: const EdgeInsets.all(12),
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
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondaryColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<TipoMantenimiento?>(
              value: _filtroTipo,
              decoration: InputDecoration(
                labelText: 'Tipo',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: [
                const DropdownMenuItem<TipoMantenimiento?>(
                  value: null,
                  child: Text('Todos'),
                ),
                ...TipoMantenimiento.values.map((tipo) => DropdownMenuItem(
                  value: tipo,
                  child: Text(tipo.displayName),
                )),
              ],
              onChanged: (value) {
                _filtroTipo = value;
                _actualizarFiltro();
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<EstadoMantenimiento?>(
              value: _filtroEstado,
              decoration: InputDecoration(
                labelText: 'Estado',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: [
                const DropdownMenuItem<EstadoMantenimiento?>(
                  value: null,
                  child: Text('Todos'),
                ),
                ...EstadoMantenimiento.values.map((estado) => DropdownMenuItem(
                  value: estado,
                  child: Text(estado.displayName),
                )),
              ],
              onChanged: (value) {
                _filtroEstado = value;
                _actualizarFiltro();
              },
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
          hintText: 'Buscar por descripción, vehículo o taller...',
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

  Widget _buildMantenimientosList() {
    return Consumer<MantenimientoProvider>(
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

        if (_mantenimientosFiltrados.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.build_circle_outlined, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  _searchController.text.isNotEmpty ||
                  _filtroTipo != null ||
                  _filtroEstado != null
                      ? 'No se encontraron mantenimientos'
                      : 'No hay mantenimientos programados',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Programa el primer mantenimiento para tu flota',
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
            itemCount: _mantenimientosFiltrados.length,
            itemBuilder: (context, index) {
              final mantenimiento = _mantenimientosFiltrados[index];
              return _buildMantenimientoCard(mantenimiento);
            },
          ),
        );
      },
    );
  }

  Widget _buildMantenimientoCard(Mantenimiento mantenimiento) {
    final esPrioritario = mantenimiento.esPrioritario;
    final estaVencido = mantenimiento.fechaProgramada.isBefore(DateTime.now()) &&
                       mantenimiento.estado == EstadoMantenimiento.programado;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _navegarADetalle(mantenimiento),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getTipoColor(mantenimiento.tipo).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getTipoIcon(mantenimiento.tipo),
                      color: _getTipoColor(mantenimiento.tipo),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mantenimiento.descripcion,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Vehículo: ${mantenimiento.vehiculoId}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) => _manejarAccion(value, mantenimiento),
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
                      if (mantenimiento.estado == EstadoMantenimiento.programado)
                        const PopupMenuItem(
                          value: 'iniciar',
                          child: Row(
                            children: [
                              Icon(Icons.play_arrow, size: 20, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Iniciar mantenimiento'),
                            ],
                          ),
                        ),
                      if (mantenimiento.estado == EstadoMantenimiento.enProgreso)
                        const PopupMenuItem(
                          value: 'completar',
                          child: Row(
                            children: [
                              Icon(Icons.check, size: 20, color: Colors.blue),
                              SizedBox(width: 8),
                              Text('Marcar completado'),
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
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getEstadoColor(mantenimiento.estado).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      mantenimiento.estado.displayName,
                      style: TextStyle(
                        color: _getEstadoColor(mantenimiento.estado),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTipoColor(mantenimiento.tipo).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      mantenimiento.tipo.displayName,
                      style: TextStyle(
                        color: _getTipoColor(mantenimiento.tipo),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (esPrioritario) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'PRIORITARIO',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                  if (estaVencido) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'VENCIDO',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Programado: ${DateFormat('dd/MM/yyyy').format(mantenimiento.fechaProgramada)}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const Spacer(),
                  if (mantenimiento.costo > 0) ...[
                    Icon(Icons.attach_money, size: 14, color: Colors.grey.shade600),
                    Text(
                      '\$${NumberFormat('#,##0').format(mantenimiento.costo)}',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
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

  void _manejarAccion(String accion, Mantenimiento mantenimiento) async {
    final provider = Provider.of<MantenimientoProvider>(context, listen: false);
    
    switch (accion) {
      case 'ver':
        _navegarADetalle(mantenimiento);
        break;
      case 'editar':
        _navegarAFormulario(mantenimiento: mantenimiento);
        break;
      case 'iniciar':
        final success = await provider.actualizarEstado(
          mantenimiento.id, 
          EstadoMantenimiento.enProgreso
        );
        _mostrarResultado(success, 'Mantenimiento iniciado', provider.errorMessage);
        break;
      case 'completar':
        final success = await provider.actualizarEstado(
          mantenimiento.id, 
          EstadoMantenimiento.completado
        );
        _mostrarResultado(success, 'Mantenimiento completado', provider.errorMessage);
        break;
      case 'eliminar':
        _confirmarEliminacion(mantenimiento);
        break;
    }
  }

  void _mostrarResultado(bool success, String mensajeExito, String? mensajeError) {
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensajeExito)),
      );
      _actualizarFiltro();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensajeError ?? 'Error en la operación')),
      );
    }
  }

  void _navegarADetalle(Mantenimiento mantenimiento) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MantenimientoDetailScreen(mantenimiento: mantenimiento),
      ),
    );
  }

  void _navegarAFormulario({Mantenimiento? mantenimiento}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MantenimientoFormScreen(mantenimiento: mantenimiento),
      ),
    ).then((_) {
      _cargarDatos();
    });
  }

  void _confirmarEliminacion(Mantenimiento mantenimiento) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar este mantenimiento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider = Provider.of<MantenimientoProvider>(context, listen: false);
              final success = await provider.eliminarMantenimiento(mantenimiento.id);
              _mostrarResultado(success, 'Mantenimiento eliminado', provider.errorMessage);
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