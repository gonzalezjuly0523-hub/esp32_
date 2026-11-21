import 'package:flutter/material.dart';

import '../models/configuracion_sensor.dart';
import '../models/lectura_sensor.dart';

class TarjetaSensor extends StatelessWidget {
  final LecturaSensor lectura;
  final ConfiguracionSensor configuracion;
  const TarjetaSensor({
    super.key,
    required this.lectura,
    required this.configuracion,
  });
  @override
  Widget build(BuildContext context) {
    final rango = configuracion.maximo - configuracion.minimo;
    final proporcion = rango > 0
        ? ((lectura.valor - configuracion.minimo) / rango)
              .clamp(0.0, 1.0)
              .toDouble()
        : 0.0;
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(configuracion.icono, size: 21),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    configuracion.nombre,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              '${lectura.valor.toStringAsFixed(1)} ${lectura.unidad}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(value: proporcion),
            const SizedBox(height: 8),
            Text(
              'ID: ${lectura.id}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
