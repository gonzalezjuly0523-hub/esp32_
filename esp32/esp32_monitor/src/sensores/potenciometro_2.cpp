#include <Arduino.h>
#include "potenciometro_2.h"
#include "../../board_config.h"
void iniciarPotenciometro2() {
 pinMode(PIN_POT_2, INPUT);
}
float leerPotenciometro2() {
 return analogRead(PIN_POT_2) * 100.0f / 4095.0f;
}