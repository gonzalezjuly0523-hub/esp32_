import 'package:flutter/material.dart';

class ConfiguracionSensor {
  final String nombre;
  final IconData icono;
  final double minimo;
  final double maximo;
  const ConfiguracionSensor({
    required this.nombre,
    required this.icono,
    required this.minimo,
    required this.maximo,
  });
  // La configuración visual NO cambia la lectura ni el servicio HTTP.
  static ConfiguracionSensor paraId(String id) {
    if (id.startsWith('temp')) {
      return const ConfiguracionSensor(
        nombre: 'Temperatura',
        icono: Icons.thermostat_outlined,
        minimo: 0,
        maximo: 50,
      );
    }
    if (id.startsWith('hum')) {
      return const ConfiguracionSensor(
        nombre: 'Humedad',
        icono: Icons.water_drop_outlined,
        minimo: 0,
        maximo: 100,
      );
    }
    if (id.startsWith('dist')) {
      return const ConfiguracionSensor(
        nombre: 'Distancia',
        icono: Icons.straighten_outlined,
        minimo: 0,
        maximo: 150,
      );
    }
    if (id.startsWith('pot')) {
      return const ConfiguracionSensor(
        nombre: 'Potenciómetro',
        icono: Icons.tune_outlined,
        minimo: 0,
        maximo: 100,
      );
    }
    if (id.startsWith('luz')) {
      return const ConfiguracionSensor(
        nombre: 'Luminosidad',
        icono: Icons.light_mode_outlined,
        minimo: 0,
        maximo: 100,
      );
    }
    return ConfiguracionSensor(
      nombre: id,
      icono: Icons.sensors_outlined,
      minimo: 0,
      maximo: 100,
    );
  }
}
