import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/consumo.dart';
import '../../providers/consumo_provider.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';
import 'consumo_form_screen.dart';

class ConsumosScreen extends StatefulWidget {
  const ConsumosScreen({super.key});

  @override
  State<ConsumosScreen> createState() => _ConsumosScreenState();
}

class _ConsumosScreenState extends State<ConsumosScreen> {
  final TextEditingController _searchController = TextEditingController();
  TipoConsumo? _filtroTipo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ConsumoProvider>(context, listen: false).cargarConsumos();
    });
    _searchController.addListener(_actualizarFiltro);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _actualizarFiltro() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Consumer<ConsumoProvider>(
        builder: (context, consumoProvider, child) {
          final consumosFiltrados = _filtrarConsumos(
            consumoProvider.consumos,
            _searchController.text,
            _filtroTipo,
          );

          if (consumoProvider.isLoading && consumoProvider.consumos.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              _buildSearchAndFilters(),
              _buildStatsCards(consumoProvider),
              Expanded(
                child: _buildConsumosList(consumosFiltrados),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navegarAFormulario,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Consumo'),
      ),
    );
  }

  List<Consumo> _filtrarConsumos(List<Consumo> consumos, String query, TipoConsumo? tipo) {
    return consumos.where((consumo) {
      final matchesSearch = query.isEmpty ||
          consumo.descripcion.toLowerCase().contains(query.toLowerCase()) ||
          (consumo.proveedor?.toLowerCase().contains(query.toLowerCase()) ?? false);
      
      final matchesType = tipo == null || consumo.tipo == tipo;
      
      return matchesSearch && matchesType;
    }).toList()..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar consumos...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              PopupMenuButton<TipoConsumo?>(
                initialValue: _filtroTipo,
                icon: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.filter_list, color: Colors.white),
                ),
                onSelected: (tipo) {
                  setState(() {
                    _filtroTipo = tipo;
                  });
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: null,
                    child: Text('Todos los tipos'),
                  ),
                  ...TipoConsumo.values.map((tipo) => PopupMenuItem(
                    value: tipo,
                    child: Text(tipo.displayName),
                  )),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(ConsumoProvider consumoProvider) {
    final combustibleTotal = consumoProvider.gastosPorTipo[TipoConsumo.combustible] ?? 0;
    final repuestosTotal = consumoProvider.gastosPorTipo[TipoConsumo.repuestos] ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Combustible',
              '\$${NumberFormat('#,##0').format(combustibleTotal)}',
              Icons.local_gas_station,
              Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Repuestos',
              '\$${NumberFormat('#,##0').format(repuestosTotal)}',
              Icons.build,
              Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Total Consumos',
              '${consumoProvider.consumos.length}',
              Icons.receipt_long,
              Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsumosList(List<Consumo> consumos) {
    if (consumos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isNotEmpty || _filtroTipo != null
                  ? 'No se encontraron consumos'
                  : 'No hay consumos registrados',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isNotEmpty || _filtroTipo != null
                  ? 'Intenta con otros filtros'
                  : 'Agrega tu primer consumo para comenzar',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await Provider.of<ConsumoProvider>(context, listen: false).cargarConsumos();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: consumos.length,
        itemBuilder: (context, index) {
          final consumo = consumos[index];
          return _buildConsumoCard(consumo);
        },
      ),
    );
  }

  Widget _buildConsumoCard(Consumo consumo) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navegarADetalle(consumo),
        borderRadius: BorderRadius.circular(12),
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
                      color: _getTipoColor(consumo.tipo).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getTipoIcon(consumo.tipo),
                      color: _getTipoColor(consumo.tipo),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          consumo.descripcion,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimaryColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          consumo.tipo.displayName,
                          style: TextStyle(
                            fontSize: 12,
                            color: _getTipoColor(consumo.tipo),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${NumberFormat('#,##0').format(consumo.costoTotal)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimaryColor,
                        ),
                      ),
                      Text(
                        DateFormat('dd/MM/yyyy').format(consumo.fecha),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.straighten, size: 16, color: AppTheme.textSecondaryColor),
                  const SizedBox(width: 4),
                  Text(
                    '${NumberFormat('#,##0.##').format(consumo.cantidad)} ${consumo.unidad}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (consumo.proveedor != null) ...[
                    Icon(Icons.store, size: 16, color: AppTheme.textSecondaryColor),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        consumo.proveedor!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondaryColor,
                        ),
                        overflow: TextOverflow.ellipsis,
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

  Color _getTipoColor(TipoConsumo tipo) {
    switch (tipo) {
      case TipoConsumo.combustible:
        return Colors.blue;
      case TipoConsumo.repuestos:
        return Colors.orange;
      case TipoConsumo.mantenimiento:
        return Colors.green;
      case TipoConsumo.otros:
        return Colors.purple;
    }
  }

  IconData _getTipoIcon(TipoConsumo tipo) {
    switch (tipo) {
      case TipoConsumo.combustible:
        return Icons.local_gas_station;
      case TipoConsumo.repuestos:
        return Icons.build;
      case TipoConsumo.mantenimiento:
        return Icons.handyman;
      case TipoConsumo.otros:
        return Icons.inventory_2;
    }
  }

  Future<void> _navegarAFormulario() async {
    final resultado = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ConsumoFormScreen(),
      ),
    );
    
    if (resultado == true && mounted) {
      Provider.of<ConsumoProvider>(context, listen: false).cargarConsumos();
    }
  }

  Future<void> _navegarADetalle(Consumo consumo) async {
    final resultado = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ConsumoFormScreen(consumo: consumo),
      ),
    );
    
    if (resultado == true && mounted) {
      Provider.of<ConsumoProvider>(context, listen: false).cargarConsumos();
    }
  }
}