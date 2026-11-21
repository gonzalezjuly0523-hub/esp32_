import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/respuesta_sensores.dart';
import '../repositories/sensor_repository.dart';
import '../services/http_sensor_service.dart';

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

  void desconectar() {
    _version++;
    _temporizador?.cancel();
    _repositorio?.cerrar();
    _repositorio = null;
    activo = false;
    datos = null;
    error = null;
    _ocupado = false;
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
