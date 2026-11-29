#include <Arduino.h>
#include "potenciometro.h"
#include "../../board_config.h"
void iniciarPotenciometro()
{
    pinMode(PIN_POT_1, INPUT);
    analogReadResolution(12);
}
float leerPotenciometro()
{
    const int bruto = analogRead(PIN_POT_1);
    return bruto * 100.0f / 4095.0f;
}