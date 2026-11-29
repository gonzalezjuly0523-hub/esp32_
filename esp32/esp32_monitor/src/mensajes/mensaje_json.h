#pragma once
#include <Arduino.h>
#include "../modelos/lectura_sensor.h"
String construirMensajeJson(const LecturaSensor* datos,
 size_t cantidad);
 