#include <dummy.h>

#include <dummy.h>

#include <Arduino.h>
#include "src/sensores/sensor_manager.h"
#include "src/servicios/wifi_manager.h"
#include "src/servicios/http_service.h"
#include "src/servicios/ble_service.h"
#include "src/mensajes/mensaje_json.h"
void setup() {
 Serial.begin(115200);
 iniciarSensores();
 actualizarSensores();
 iniciarRed();
 iniciarBle();
}
void loop() {
 actualizarSensores();
 actualizarRed();
 iniciarHttp();
 atenderHttp();
 static unsigned long ultimoMensajeBle = 0;
if (millis() - ultimoMensajeBle >= 2000UL) {
ultimoMensajeBle = millis();
if (clienteBleConectado()) {
LecturaSensor lecturas[8];
const size_t cantidad = copiarLecturas(lecturas, 8);
if (cantidad > 0) {
prepararTramaBle(construirMensajeJson(lecturas, cantidad));
}
}
}
atenderBle();
}

