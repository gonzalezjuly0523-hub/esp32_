import '../models/respuesta_sensores.dart';
// En etapas posteriores, Serial y BLE implementarán el mismo contrato.
abstract class ServicioSensores {
  Future<RespuestaSensores> obtenerLecturas();
  void cerrar();
}