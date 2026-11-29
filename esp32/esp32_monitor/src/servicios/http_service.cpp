#include <Arduino.h>
#include <WebServer.h>
#include "http_service.h"
#include "wifi_manager.h"
#include "../sensores/sensor_manager.h"
#include "../mensajes/mensaje_json.h"
namespace {
 WebServer servidor(80);
 bool rutasRegistradas = false;
 bool escuchando = false;
 void responderSensores() {
 LecturaSensor datos[8];
 const size_t n = copiarLecturas(datos, 8);
 servidor.send(200, "application/json; charset=utf-8",
 construirMensajeJson(datos, n));
 }
 void responderSalud() {
 servidor.send(200, "application/json; charset=utf-8",
 "{\"status\":\"ok\",\"device\":\"esp32_01\"}");
 }
}
void iniciarHttp() {
 if (!rutasRegistradas) {
 servidor.on("/sensores", HTTP_GET, responderSensores);
 servidor.on("/health", HTTP_GET, responderSalud);
 servidor.onNotFound([]() {
 servidor.send(404, "application/json; charset=utf-8",
 "{\"error\":\"Ruta no encontrada\"}");
 });
 servidor.enableCORS(true); // Solo red local de prueba
 rutasRegistradas = true;
 }
 if (!redDisponible()) {
 if (escuchando) {
 servidor.stop();
 escuchando = false;
 }
 return;
 }
 if (!escuchando) {
 servidor.begin();
 escuchando = true;
 Serial.print("HTTP activo: http://");
 Serial.print(ipActual());
 Serial.println("/sensores");
 }
}
void atenderHttp() {
 if (escuchando && redDisponible()) {
 servidor.handleClient();
 }
}