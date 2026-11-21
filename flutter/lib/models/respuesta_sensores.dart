import 'lectura_sensor.dart';

class RespuestaSensores {
  final String dispositivo;
  final int tiempoMs;
  final List<LecturaSensor> lecturas;

  const RespuestaSensores({
    required this.dispositivo,
    required this.tiempoMs,
    required this.lecturas,
  });

 factory RespuestaSensores.fromJson(Map<String, dynamic> json) {
  final dispositivo = json['device'];
  final tiempo = json['timestamp_ms'];
  final lecturas = json['readings'];
  if (dispositivo is! String || tiempo is! int || lecturas is! List) {
    throw const FormatException('Respuesta JSON incompatible.');
  }

  return RespuestaSensores(
    dispositivo: dispositivo,
    tiempoMs: tiempo,
    lecturas: lecturas.map((item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Elemento de readings inválido.');
    }

    return LecturaSensor.fromJson(item);
    }).toList(growable: false),
    );
 }
}
