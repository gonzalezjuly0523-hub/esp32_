class LecturaSensor {
  final String id;
  final double valor;
  final String unidad;
  const LecturaSensor({
    required this.id,
    required this.valor,
    required this.unidad,
  });

  factory LecturaSensor.fromJson(Map<String, dynamic> json) {
    final id = json['sensor_id'];
    final valor = json['value'];
    final unidad = json['unit'];
    if (id is! String || id.isEmpty || valor is! num || unidad is! String) {
      throw const FormatException('Una lectura no cumple el contrato JSON.');
    }
    final numero = valor.toDouble();
    if (!numero.isFinite) {
      throw const FormatException('La lectura contiene un valor no finito.');
    }
    return LecturaSensor(id: id, valor: numero, unidad: unidad);
    }
}