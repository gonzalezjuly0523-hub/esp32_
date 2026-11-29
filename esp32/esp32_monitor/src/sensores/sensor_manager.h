#pragma once
#include <Arduino.h>
#include "../modelos/lectura_sensor.h"
using FuncionLectura = float (*)();
void iniciarSensores();
void actualizarSensores();
size_t copiarLecturas(LecturaSensor* destino,
    size_t capacidad);
 