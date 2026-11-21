import '../models/respuesta_sensores.dart';
import '../services/servicio_sensores.dart';

// Punto de acceso único a los datos, independientemente del transporte.
class SensorRepository {
  final ServicioSensores servicio;
  SensorRepository(this.servicio);
  Future<RespuestaSensores> obtener() => servicio.obtenerLecturas();
  void cerrar() => servicio.cerrar();
}
