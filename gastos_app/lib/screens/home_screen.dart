import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/gasto.dart';
import 'formulario_screen.dart';
import 'detalle_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Gasto> _gastos = [];
  double _total = 0.0;
  String _categoriaSeleccionada = 'Todas';
  bool _cargando = true;

  static const List<String> _categorias = [
    'Todas',
    'Alimentación',
    'Transporte',
    'Salud',
    'Entretenimiento',
    'Educación',
    'Servicios',
    'Otro',
  ];

  static const Map<String, IconData> _iconos = {
    'Alimentación': Icons.restaurant,
    'Transporte': Icons.directions_bus,
    'Salud': Icons.local_hospital,
    'Entretenimiento': Icons.movie,
    'Educación': Icons.school,
    'Servicios': Icons.home,
    'Otro': Icons.more_horiz,
  };

  static const Map<String, Color> _colores = {
    'Alimentación': Color(0xFFFF6B6B),
    'Transporte': Color(0xFF4ECDC4),
    'Salud': Color(0xFF45B7D1),
    'Entretenimiento': Color(0xFFFFBE0B),
    'Educación': Color(0xFF8338EC),
    'Servicios': Color(0xFF06D6A0),
    'Otro': Color(0xFF888888),
  };

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    final gastos = _categoriaSeleccionada == 'Todas'
        ? await DatabaseHelper.instance.obtenerGastos()
        : await DatabaseHelper.instance
            .obtenerGastosPorCategoria(_categoriaSeleccionada);
    final total = await DatabaseHelper.instance.obtenerTotal();
    setState(() {
      _gastos = gastos;
      _total = total;
      _cargando = false;
    });
  }

  Future<void> _eliminarGasto(Gasto gasto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar gasto'),
        content: Text('¿Deseas eliminar "${gasto.titulo}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmar == true) {
      await DatabaseHelper.instance.eliminarGasto(gasto.id!);
      _cargarDatos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Gasto eliminado'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formato = NumberFormat.currency(locale: 'es_CO', symbol: '\$');
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Mis Gastos',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF2D3250),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context, '/resumen')
                .then((_) => _cargarDatos()),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Color(0xFF2D3250),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total gastado',
                    style: TextStyle(color: Colors.white60, fontSize: 14)),
                const SizedBox(height: 4),
                Text(formato.format(_total),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${_gastos.length} registro(s)',
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _categorias.length,
              itemBuilder: (ctx, i) {
                final cat = _categorias[i];
                final sel = _categoriaSeleccionada == cat;
                return GestureDetector(
                  onTap: () {
                    setState(() => _categoriaSeleccionada = cat);
                    _cargarDatos();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: sel ? const Color(0xFF2D3250) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: sel
                              ? const Color(0xFF2D3250)
                              : Colors.grey.shade300),
                    ),
                    child: Text(cat,
                        style: TextStyle(
                            color: sel ? Colors.white : Colors.grey[700],
                            fontWeight:
                                sel ? FontWeight.bold : FontWeight.normal,
                            fontSize: 13)),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : _gastos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long,
                                size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 12),
                            Text('Sin gastos registrados',
                                style: TextStyle(color: Colors.grey[500])),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _gastos.length,
                        itemBuilder: (ctx, i) {
                          final g = _gastos[i];
                          final color =
                              _colores[g.categoria] ?? const Color(0xFF888888);
                          final icono =
                              _iconos[g.categoria] ?? Icons.more_horiz;
                          return Dismissible(
                            key: Key(g.id.toString()),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(16)),
                              child:
                                  const Icon(Icons.delete, color: Colors.white),
                            ),
                            confirmDismiss: (_) async {
                              await _eliminarGasto(g);
                              return false;
                            },
                            child: GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => DetalleScreen(gasto: g)),
                              ).then((_) => _cargarDatos()),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2))
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                          color: color.withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      child:
                                          Icon(icono, color: color, size: 24),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(g.titulo,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15)),
                                          const SizedBox(height: 2),
                                          Text('${g.categoria} • ${g.fecha}',
                                              style: TextStyle(
                                                  color: Colors.grey[500],
                                                  fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    Text(formato.format(g.monto),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: Color(0xFF2D3250))),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormularioScreen()),
        ).then((_) => _cargarDatos()),
        backgroundColor: const Color(0xFF2D3250),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nuevo gasto', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}
