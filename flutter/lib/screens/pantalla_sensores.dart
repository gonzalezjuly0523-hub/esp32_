import 'package:flutter/material.dart';

import '../controllers/sensor_controller.dart';
import '../models/configuracion_sensor.dart';
import '../widgets/tarjeta_sensor.dart';
import '../widgets/grafica_distancia.dart';

class PantallaSensores extends StatefulWidget {
  const PantallaSensores({super.key});
  @override
  State<PantallaSensores> createState() => _PantallaSensoresState();
}

class _PantallaSensoresState extends State<PantallaSensores> {
  final SensorController _controlador = SensorController();
  final TextEditingController _host = TextEditingController(text: '127.0.0.1');
  final TextEditingController _puerto = TextEditingController(text: '8000');
  bool _mostrarGrafica = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _conectar());
  }

  void _conectar() {
    final puerto = int.tryParse(_puerto.text.trim());
    if (puerto == null ||
        puerto < 1 ||
        puerto > 65535 ||
        _host.text.trim().isEmpty ||
        _host.text.contains('://')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escribir solo IP/host (sin http://) y puerto válido.'),
        ),
      );
      return;
    }
    _controlador.conectar(host: _host.text.trim(), puerto: puerto);
  }

  @override
  void dispose() {
    _controlador.dispose();
    _host.dispose();
    _puerto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Monitoreo de sensores · TDAW')),
      body: AnimatedBuilder(
        animation: _controlador,
        builder: (context, _) {
          final datos = _controlador.datos;
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                'Conexión HTTP',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text('Configurar la computadora simuladora o el ESP32 real.'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  SizedBox(
                    width: 220,
                    child: TextField(
                      controller: _host,
                      decoration: const InputDecoration(
                        labelText: 'IP o host',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: TextField(
                      controller: _puerto,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Puerto',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: _conectar,
                    child: const Text('Conectar'),
                  ),
                  OutlinedButton(
                    onPressed: _controlador.activo
                        ? _controlador.actualizar
                        : null,
                    child: const Text('Actualizar'),
                  ),
                  OutlinedButton(
                    onPressed: _controlador.activo
                        ? _controlador.desconectar
                        : null,
                    child: const Text('Desconectar'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _controlador.conectandoBle
                        ? null
                        : () {
                            _controlador.conectarBle();
                          },
                    icon: const Icon(Icons.bluetooth),
                    label: const Text('Conectar BLE'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                _controlador.activo
                    ? 'Consultando: http://${_host.text.trim()}:${_puerto.text.trim()}/sensores'
                    : 'Sin conexión activa',
              ),
              if (_controlador.cargando) const LinearProgressIndicator(),
              if (_controlador.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'Error: ${_controlador.error}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                'Lecturas recibidas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                datos == null
                    ? 'Sin datos todavía.'
                    : '${datos.dispositivo} · ${datos.lecturas.length} sensores · tiempo de origen: ${datos.tiempoMs} ms',
              ),
              const SizedBox(height: 12),
              if (datos != null)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final ancho = constraints.maxWidth;
                    final columnas = ancho >= 900
                        ? 3
                        : ancho >= 600
                        ? 2
                        : 1;
                    final tarjetaAncho =
                        (ancho - 12 * (columnas - 1)) / columnas;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: datos.lecturas
                          .map(
                            (lectura) => SizedBox(
                              width: tarjetaAncho,
                              child: TarjetaSensor(
                                key: ValueKey(lectura.id),
                                lectura: lectura,
                                configuracion: ConfiguracionSensor.paraId(
                                  lectura.id,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              const SizedBox(height: 16),
              SwitchListTile.adaptive(
                title: const Text('Mostrar gráfica de distancia'),
                value: _mostrarGrafica,
                onChanged: (valor) => setState(() => _mostrarGrafica = valor),
              ),
              if (_mostrarGrafica)
                GraficaDistancia(muestras: _controlador.historialDistancia),
            ],
          );
        },
      ),
    );
  }
}
