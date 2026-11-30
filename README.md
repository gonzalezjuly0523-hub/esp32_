# Proyecto final TDAW: ESP32 y Flutter
Aplicación de monitoreo de sensores mediante Wi-Fi y HTTP.
Partes del proyecto:
- simulador: servidor de pruebas en Python.
- flutter: cliente de visualización.
- esp32: firmware con lecturas físicas.
Endpoints: GET /health y GET /sensores.
Cada cambio funcional se documentará con Git.

## Probar el sistema
1. Ejecutar python servidor.py desde simulador/.
2. Ejecutar flutter run -d chrome desde flutter/.
3. Configurar 127.0.0.1 y puerto 8000.