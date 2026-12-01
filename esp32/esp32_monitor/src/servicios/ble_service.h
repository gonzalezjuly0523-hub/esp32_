#pragma once
#include <Arduino.h>
void iniciarBle();
bool clienteBleConectado();
void prepararTramaBle(const String& mensajeJson);
void atenderBle();
