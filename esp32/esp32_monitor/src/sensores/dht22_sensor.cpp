#include <Arduino.h>
#include <DHTesp.h>
#include <math.h>
#include "dht22_sensor.h"
#include "../../board_config.h"
namespace
{
    DHTesp dht;
    float temperatura = NAN;
    float humedad = NAN;
}
void iniciarDht22()
{
    dht.setup(PIN_DHT, DHTesp::DHT22);
}
void actualizarDht22()
{
    const TempAndHumidity datos = dht.getTempAndHumidity();
    temperatura = isfinite(datos.temperature)
                      ? datos.temperature
                      : NAN;
    humedad = isfinite(datos.humidity)
                  ? datos.humidity
                  : NAN;
}
float leerTemperatura() { return temperatura; }
float leerHumedad() { return humedad; }