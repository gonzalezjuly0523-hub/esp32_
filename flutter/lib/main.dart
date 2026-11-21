import 'package:flutter/material.dart';

import 'screens/pantalla_sensores.dart';

void main() => runApp(const AppSensores());

class AppSensores extends StatelessWidget {
  const AppSensores({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Monitoreo ESP32 · TDAW',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF147D89)),
        useMaterial3: true,
      ),
      home: const PantallaSensores(),
    );
  }
}
