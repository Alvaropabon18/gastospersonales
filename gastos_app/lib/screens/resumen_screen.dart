import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';

class ResumenScreen extends StatefulWidget {
  const ResumenScreen({super.key});

  @override
  State<ResumenScreen> createState() => _ResumenScreenState();
}

class _ResumenScreenState extends State<ResumenScreen> {
  Map<String, double> _totales = {};
  double _totalGeneral = 0;
  bool _cargando = true;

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
    _cargarResumen();
  }

  Future<void> _cargarResumen() async {
    final gastos = await DatabaseHelper.instance.obtenerGastos();
    final Map<String, double> totales = {};
    double total = 0;
    for (final g in gastos) {
      totales[g.categoria] = (totales[g.categoria] ?? 0) + g.monto;
      total += g.monto;
    }
    setState(() {
      _totales = totales;
      _totalGeneral = total;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final formato = NumberFormat.currency(locale: 'es_CO', symbol: '\$');
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Resumen por Categoría',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF2D3250),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _totales.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bar_chart, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      Text('Sin datos para mostrar',
                          style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                          color: const Color(0xFF2D3250),
                          borderRadius: BorderRadius.circular(20)),
                      child: Column(
                        children: [
                          const Text('Total General',
                              style: TextStyle(
                                  color: Colors.white60, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(formato.format(_totalGeneral),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Distribución por categoría',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF2D3250))),
                    const SizedBox(height: 12),
                    ..._totales.entries.map((entry) {
                      final porcentaje =
                          _totalGeneral > 0 ? entry.value / _totalGeneral : 0.0;
                      final color =
                          _colores[entry.key] ?? const Color(0xFF888888);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2))
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(children: [
                                  Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle)),
                                  const SizedBox(width: 8),
                                  Text(entry.key,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                ]),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(formato.format(entry.value),
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: color)),
                                    Text(
                                        '${(porcentaje * 100).toStringAsFixed(1)}%',
                                        style: TextStyle(
                                            color: Colors.grey[500],
                                            fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: porcentaje,
                                minHeight: 8,
                                backgroundColor: Colors.grey[200],
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(color),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
    );
  }
}
