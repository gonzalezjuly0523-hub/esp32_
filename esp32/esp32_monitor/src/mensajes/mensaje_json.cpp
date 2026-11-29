#include <Arduino.h>
#include "mensaje_json.h"
String construirMensajeJson(const LecturaSensor* datos,
 size_t cantidad) {
 String json = "{\"device\":\"esp32_01\",\"timestamp_ms\":";
 json += String(millis());
 json += ",\"readings\":[";
 for (size_t i = 0; i < cantidad; ++i) {
 if (i > 0) json += ',';
 json += "{\"sensor_id\":\"";
 json += datos[i].id;
 json += "\",\"value\":";
 json += String(datos[i].valor, 1);
 json += ",\"unit\":\"";
 json += datos[i].unidad;
 json += "\"}";
 }
 json += "]}";
 return json;
}
