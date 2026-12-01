import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_web_bluetooth/flutter_web_bluetooth.dart';
import '../models/respuesta_sensores.dart';
import 'servicio_sensores.dart';
class BleSensorService implements ServicioSensores {
static const String uuidServicio =
'19b10000-e8f2-537e-4f6c-d104768a1214';
static const String uuidDatos =
'19b10001-e8f2-537e-4f6c-d104768a1214';
BluetoothDevice? _dispositivo;
BluetoothCharacteristic? _caracteristica;
StreamSubscription<ByteData>? _suscripcion;
final List<int> _buffer = [];
Completer<void>? _primeraLectura;
RespuestaSensores? _ultimaRespuesta;
bool _cerrado = false;
Future<void> conectar() async {
final api = FlutterWebBluetooth.instance;
if (!api.isBluetoothApiSupported) {
throw StateError('El navegador no admite Web Bluetooth.');
}
// Iniciar el selector inmediatamente desde onPressed.
final dispositivo = await api.requestDevice(
RequestOptionsBuilder.acceptAllDevices(
optionalServices: [uuidServicio],
),
);
if (_cerrado) return;
_dispositivo = dispositivo;
await dispositivo.connect();
final servicios = await dispositivo.discoverServices();
final servicio = servicios.firstWhere(
(s) => s.uuid.toLowerCase() == uuidServicio,
orElse: () => throw StateError('Servicio GATT no encontrado.'),
);
_caracteristica = await servicio.getCharacteristic(uuidDatos);
_primeraLectura = Completer<void>();
_suscripcion = _caracteristica!.value.listen(_recibir);
await _caracteristica!.startNotifications();
await _primeraLectura!.future.timeout(
const Duration(seconds: 15),
);
}
void _recibir(ByteData datos) {
if (_cerrado) return;
final bytes = datos.buffer.asUint8List(
datos.offsetInBytes, datos.lengthInBytes);
for (final b in bytes) {
if (b != 10) {
_buffer.add(b);
if (_buffer.length > 8192) _buffer.clear();
continue;
}
try {
final json = jsonDecode(utf8.decode(_buffer));
if (json is! Map<String, dynamic>) continue;
_ultimaRespuesta = RespuestaSensores.fromJson(json);
final espera = _primeraLectura;
if (espera != null && !espera.isCompleted) {
espera.complete();
}
} catch (_) {
// Trama incompleta: descartar hasta el siguiente mensaje.
} finally {
_buffer.clear();
}
}
}
@override
Future<RespuestaSensores> obtenerLecturas() async {
final valor = _ultimaRespuesta;
if (valor == null) {
throw StateError('Aún no se recibe una lectura BLE.');
}
return valor;
}
@override
void cerrar() {
_cerrado = true;
final sub = _suscripcion;
if (sub != null) unawaited(sub.cancel());
final c = _caracteristica;
if (c != null && c.isNotifying) {
unawaited(c.stopNotifications());
}
_dispositivo?.disconnect();
_buffer.clear();
_ultimaRespuesta = null;
}
}