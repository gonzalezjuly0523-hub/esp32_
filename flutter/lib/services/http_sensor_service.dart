import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/respuesta_sensores.dart';
import 'servicio_sensores.dart';

class HttpSensorService implements ServicioSensores {
  final Uri endpoint;
  final http.Client _cliente = http.Client();
  HttpSensorService({required String host, required int port})
    : endpoint = Uri(scheme: 'http', host: host, port: port, path: '/sensores');
  @override
  Future<RespuestaSensores> obtenerLecturas() async {
    final respuesta = await _cliente
        .get(endpoint)
        .timeout(const Duration(seconds: 4));
    if (respuesta.statusCode != 200) {
      throw Exception('Servidor HTTP ${respuesta.statusCode}');
    }
    final contenido = jsonDecode(utf8.decode(respuesta.bodyBytes));
    if (contenido is! Map<String, dynamic>) {
      throw const FormatException('El servidor no devolvió un objeto JSON.');
    }
    return RespuestaSensores.fromJson(contenido);
  }

  @override
  void cerrar() => _cliente.close();
}
