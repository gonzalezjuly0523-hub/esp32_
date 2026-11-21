import 'package:flutter_test/flutter_test.dart';
import 'package:monitoreo_sensores/models/lectura_sensor.dart';
import 'package:monitoreo_sensores/models/respuesta_sensores.dart';

void main() {
  test('Convierte una lectura JSON válida', () {
    final lectura = LecturaSensor.fromJson({
      'sensor_id': 'temp_01',
      'value': 25,
      'unit': '°C',
    });
    expect(lectura.valor, 25.0);
    expect(lectura.unidad, '°C');
  });
  test('Rechaza una respuesta mal formada', () {
    expect(
      () => RespuestaSensores.fromJson({
        'device': 'simulador_01',
        'timestamp_ms': 10,
        'readings': [
          {'sensor_id': 'a', 'value': 'invalido', 'unit': '%'},
        ],
      }),
      throwsFormatException,
    );
  });
}
