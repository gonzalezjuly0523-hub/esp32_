#include <Arduino.h>
#include <math.h>
#include "sensor_manager.h"
#include "potenciometro.h"
#include "dht22_sensor.h"
#include "ultrasonico.h"
#include "potenciometro_2.h"
namespace {
 constexpr size_t MAX_SENSORES = 8;
 constexpr unsigned long INTERVALO_MS = 2000;
 struct Registro {
 const char* id;
 const char* unidad;
 FuncionLectura leer;
 };
 Registro sensores[MAX_SENSORES];
 LecturaSensor ultimas[MAX_SENSORES];
 size_t cantidad = 0;
 size_t validas = 0;
 unsigned long ultimaMuestra = 0;
 bool primera = true;
 void registrar(const char* id, const char* unidad,
 FuncionLectura lector) {
 if (cantidad < MAX_SENSORES && lector != nullptr) {
 sensores[cantidad++] = {id, unidad, lector};
 }
 }
}
void iniciarSensores() {
 iniciarPotenciometro();
 iniciarDht22();
 iniciarUltrasonico();
 iniciarPotenciometro2();
 registrar("pot_01", "%", leerPotenciometro);
 registrar("temp_01", "°C", leerTemperatura);
 registrar("hum_01", "%", leerHumedad);
 registrar("dist_01", "cm", leerDistancia);
 registrar("pot_02", "%", leerPotenciometro2);
}
void actualizarSensores() {
 const unsigned long ahora = millis();
 if (!primera && ahora - ultimaMuestra < INTERVALO_MS) {
 return;
 }
 primera = false;
 ultimaMuestra = ahora;
 actualizarDht22();
 validas = 0;
 for (size_t i = 0; i < cantidad; ++i) {
 const float valor = sensores[i].leer();
 if (!isfinite(valor)) continue;
 ultimas[validas++] = {
 sensores[i].id, valor, sensores[i].unidad
 };
 }
}
size_t copiarLecturas(LecturaSensor* salida,
 size_t capacidad) {
 if (salida == nullptr) return 0;
 const size_t n = (validas < capacidad)
 ? validas : capacidad;
 for (size_t i = 0; i < n; ++i) {
 salida[i] = ultimas[i];
 }
 return n;
}