#include <Arduino.h>
#include <math.h>
#include "ultrasonico.h"
#include "../../board_config.h"
void iniciarUltrasonico() {
 pinMode(PIN_TRIG, OUTPUT);
 pinMode(PIN_ECHO, INPUT);
 digitalWrite(PIN_TRIG, LOW);
}
float leerDistancia() {
 digitalWrite(PIN_TRIG, LOW);
 delayMicroseconds(2);
 digitalWrite(PIN_TRIG, HIGH);
 delayMicroseconds(10);
 digitalWrite(PIN_TRIG, LOW);
 const unsigned long microsegundos =
 pulseIn(PIN_ECHO, HIGH, 25000UL);
 if (microsegundos == 0) return NAN;
 return microsegundos * 0.0343f / 2.0f;
}