class Gasto {
  final int? id;
  final String titulo;
  final double monto;
  final String categoria;
  final String fecha;
  final String? descripcion;

  Gasto({
    this.id,
    required this.titulo,
    required this.monto,
    required this.categoria,
    required this.fecha,
    this.descripcion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'monto': monto,
      'categoria': categoria,
      'fecha': fecha,
      'descripcion': descripcion ?? '',
    };
  }

  factory Gasto.fromMap(Map<String, dynamic> map) {
    return Gasto(
      id: map['id'],
      titulo: map['titulo'],
      monto: map['monto'],
      categoria: map['categoria'],
      fecha: map['fecha'],
      descripcion: map['descripcion'],
    );
  }
}
