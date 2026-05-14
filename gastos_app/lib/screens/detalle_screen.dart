import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/gasto.dart';
import '../db/database_helper.dart';
import 'formulario_screen.dart';

class DetalleScreen extends StatelessWidget {
  final Gasto gasto;
  const DetalleScreen({super.key, required this.gasto});

  static const Map<String, Color> _colores = {
    'Alimentación': Color(0xFFFF6B6B),
    'Transporte': Color(0xFF4ECDC4),
    'Salud': Color(0xFF45B7D1),
    'Entretenimiento': Color(0xFFFFBE0B),
    'Educación': Color(0xFF8338EC),
    'Servicios': Color(0xFF06D6A0),
    'Otro': Color(0xFF888888),
  };

  static const Map<String, IconData> _iconos = {
    'Alimentación': Icons.restaurant,
    'Transporte': Icons.directions_bus,
    'Salud': Icons.local_hospital,
    'Entretenimiento': Icons.movie,
    'Educación': Icons.school,
    'Servicios': Icons.home,
    'Otro': Icons.more_horiz,
  };

  Color get _color => _colores[gasto.categoria] ?? const Color(0xFF888888);
  IconData get _icono => _iconos[gasto.categoria] ?? Icons.more_horiz;

  Future<void> _eliminar(BuildContext context) async {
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
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Gasto eliminado'), backgroundColor: Colors.red),
        );
        Navigator.pop(context);
      }
    }
  }

  Widget _fila(IconData icono, String etiqueta, String valor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, color: const Color(0xFF2D3250), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(etiqueta,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              const SizedBox(height: 2),
              Text(valor,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final formato = NumberFormat.currency(locale: 'es_CO', symbol: '\$');
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Detalle del Gasto',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF2D3250),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => FormularioScreen(gasto: gasto)),
            ).then((_) => Navigator.pop(context)),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: () => _eliminar(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                        color: _color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20)),
                    child: Icon(_icono, color: _color, size: 36),
                  ),
                  const SizedBox(height: 16),
                  Text(gasto.titulo,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(formato.format(gasto.monto),
                      style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: _color)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Column(
                children: [
                  _fila(Icons.category, 'Categoría', gasto.categoria),
                  const Divider(height: 24),
                  _fila(Icons.calendar_today, 'Fecha', gasto.fecha),
                  if (gasto.descripcion != null &&
                      gasto.descripcion!.isNotEmpty) ...[
                    const Divider(height: 24),
                    _fila(Icons.notes, 'Descripción', gasto.descripcion!),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
