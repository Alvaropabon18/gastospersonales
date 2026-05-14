import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/gasto.dart';

class FormularioScreen extends StatefulWidget {
  final Gasto? gasto;
  const FormularioScreen({super.key, this.gasto});

  @override
  State<FormularioScreen> createState() => _FormularioScreenState();
}

class _FormularioScreenState extends State<FormularioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();

  String _categoriaSeleccionada = 'Alimentación';
  DateTime _fechaSeleccionada = DateTime.now();
  bool _guardando = false;

  static const List<String> _categorias = [
    'Alimentación',
    'Transporte',
    'Salud',
    'Entretenimiento',
    'Educación',
    'Servicios',
    'Otro',
  ];

  bool get _esEdicion => widget.gasto != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      final g = widget.gasto!;
      _tituloCtrl.text = g.titulo;
      _montoCtrl.text = g.monto.toStringAsFixed(0);
      _descripcionCtrl.text = g.descripcion ?? '';
      _categoriaSeleccionada = g.categoria;
      _fechaSeleccionada = DateFormat('dd/MM/yyyy').parse(g.fecha);
    }
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _montoCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF2D3250)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _fechaSeleccionada = picked);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final gasto = Gasto(
      id: widget.gasto?.id,
      titulo: _tituloCtrl.text.trim(),
      monto: double.parse(_montoCtrl.text.trim()),
      categoria: _categoriaSeleccionada,
      fecha: DateFormat('dd/MM/yyyy').format(_fechaSeleccionada),
      descripcion: _descripcionCtrl.text.trim(),
    );

    if (_esEdicion) {
      await DatabaseHelper.instance.actualizarGasto(gasto);
    } else {
      await DatabaseHelper.instance.insertarGasto(gasto);
    }

    setState(() => _guardando = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_esEdicion ? 'Gasto actualizado' : 'Gasto registrado'),
        backgroundColor: const Color(0xFF06D6A0),
      ));
      Navigator.pop(context);
    }
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2D3250), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  Widget _label(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(texto,
          style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Color(0xFF2D3250))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Gasto' : 'Nuevo Gasto',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF2D3250),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Título del gasto *'),
              TextFormField(
                controller: _tituloCtrl,
                decoration: _inputDecoration('Ej: Almuerzo, Bus, Factura...'),
                textCapitalization: TextCapitalization.sentences,
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return 'El título es obligatorio';
                  if (v.trim().length < 3) return 'Mínimo 3 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _label('Monto (COP) *'),
              TextFormField(
                controller: _montoCtrl,
                decoration: _inputDecoration('0'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return 'El monto es obligatorio';
                  final monto = double.tryParse(v);
                  if (monto == null || monto <= 0)
                    return 'Ingresa un monto válido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _label('Categoría *'),
              DropdownButtonFormField<String>(
                value: _categoriaSeleccionada,
                decoration: _inputDecoration(''),
                items: _categorias
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _categoriaSeleccionada = v!),
              ),
              const SizedBox(height: 16),
              _label('Fecha *'),
              GestureDetector(
                onTap: _seleccionarFecha,
                child: AbsorbPointer(
                  child: TextFormField(
                    decoration: _inputDecoration('').copyWith(
                      hintText:
                          DateFormat('dd/MM/yyyy').format(_fechaSeleccionada),
                      suffixIcon: const Icon(Icons.calendar_today,
                          color: Color(0xFF2D3250)),
                    ),
                    controller: TextEditingController(
                        text: DateFormat('dd/MM/yyyy')
                            .format(_fechaSeleccionada)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _label('Descripción (opcional)'),
              TextFormField(
                controller: _descripcionCtrl,
                decoration: _inputDecoration('Agrega una nota o detalle...'),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _guardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D3250),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _guardando
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _esEdicion ? 'Actualizar gasto' : 'Registrar gasto',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
