import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/respuesta_sensores.dart';
import '../repositories/sensor_repository.dart';
import '../services/http_sensor_service.dart';
import '../models/muestra_distancia.dart';
import '../services/ble_sensor_service.dart';

class SensorController extends ChangeNotifier {
  SensorRepository? _repositorio;
  Timer? _temporizador;
  int _version = 0;
  bool _ocupado = false;
  bool _destruido = false;
  RespuestaSensores? datos;
  String? error;
  bool activo = false;
  bool get cargando => _ocupado;
  bool conectandoBle = false;
  final List<MuestraDistancia> historialDistancia = [];
  int? _ultimoTiempoDistancia;
  void _registrarDistancia(RespuestaSensores respuesta) {
    if (_ultimoTiempoDistancia == respuesta.tiempoMs) return;
    for (final lectura in respuesta.lecturas) {
      if (lectura.id != 'dist_01' || !lectura.valor.isFinite) continue;
      _ultimoTiempoDistancia = respuesta.tiempoMs;
      historialDistancia.add(
        MuestraDistancia(instante: DateTime.now(), centimetros: lectura.valor),
      );
      if (historialDistancia.length > 60) {
        historialDistancia.removeAt(0);
      }
      break;
    }
  }

  void _limpiarHistorial() {
    historialDistancia.clear();
    _ultimoTiempoDistancia = null;
  }

  void conectar({required String host, required int puerto}) {
    if (host.trim().isEmpty || puerto < 1 || puerto > 65535) {
      throw const FormatException('Indicar host y puerto válidos.');
    }
    _version++;
    _temporizador?.cancel();
    _repositorio?.cerrar();
    _repositorio = SensorRepository(
      HttpSensorService(host: host.trim(), port: puerto),
    );
    activo = true;
    _ocupado = false;
    datos = null;
    error = null;
    _limpiarHistorial();
    notifyListeners();
    actualizar();
    _temporizador = Timer.periodic(
      const Duration(seconds: 2),
      (_) => actualizar(),
    );
  }

  Future<void> actualizar() async {
    if (!activo || _ocupado || _repositorio == null) return;
    final versionActual = _version;
    final repositorioActual = _repositorio!;
    _ocupado = true;
    notifyListeners();
    try {
      final nuevo = await repositorioActual.obtener();
      if (_destruido || versionActual != _version) return;
      datos = nuevo;
      _registrarDistancia(nuevo);
      error = null;
    } catch (e) {
      if (_destruido || versionActual != _version) return;
      error = e.toString();
    } finally {
      if (!_destruido && versionActual == _version) {
        _ocupado = false;
        notifyListeners();
      }
    }
  }

  Future<void> conectarBle() async {
    if (conectandoBle) return;
    conectandoBle = true;
    notifyListeners();
    final servicio = BleSensorService();
    try {
      await servicio.conectar();
      if (_destruido) {
        servicio.cerrar();
        return;
      }
      _version++;
      _temporizador?.cancel();
      _repositorio?.cerrar();
      _repositorio = SensorRepository(servicio);
      activo = true;
      _ocupado = false;
      datos = null;
      error = null;
      _limpiarHistorial();
      notifyListeners();
      await actualizar();
      _temporizador = Timer.periodic(
        const Duration(seconds: 2),
        (_) => actualizar(),
      );
    } catch (e) {
      servicio.cerrar();
      error = 'BLE: $e';
      if (!_destruido) notifyListeners();
    } finally {
      conectandoBle = false;
      if (!_destruido) notifyListeners();
    }
  }

  void desconectar() {
    _version++;
    _temporizador?.cancel();
    _repositorio?.cerrar();
    _repositorio = null;
    activo = false;
    datos = null;
    error = null;
    _ocupado = false;
    _limpiarHistorial();
    notifyListeners();
  }

  @override
  void dispose() {
    _destruido = true;
    _version++;
    _temporizador?.cancel();
    _repositorio?.cerrar();
    super.dispose();
  }
}
