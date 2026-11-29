#include <dummy.h>

#include <dummy.h>

#include <Arduino.h>
#include "src/sensores/sensor_manager.h"
#include "src/servicios/wifi_manager.h"
#include "src/servicios/http_service.h"
void setup() {
 Serial.begin(115200);
 iniciarSensores();
 actualizarSensores();
 iniciarRed();
}
void loop() {
 actualizarSensores();
 actualizarRed();
 iniciarHttp();
 atenderHttp();
}

