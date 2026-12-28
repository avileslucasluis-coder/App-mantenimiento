enum TipoMovimiento {
  entrada('ENTRADA'),
  salida('SALIDA');

  const TipoMovimiento(this.api);
  final String api;
}

class Movimiento {
  Movimiento.fromJson(Map<String, dynamic> json)
    : tipo = TipoMovimiento.values.firstWhere((t) => t.api == json['tipo']),
      cantidad = (json['cantidad'] as num).toInt(),
      motivo = (json['motivo'] as String?)?.trim() ?? '',
      producto = (json['producto'] as Map?)?['nombre']?.toString() ?? '',
      fecha = DateTime.parse(json['fecha'] as String).toLocal();
  final TipoMovimiento tipo;
  final int cantidad;
  final String motivo, producto;
  final DateTime fecha;
}
