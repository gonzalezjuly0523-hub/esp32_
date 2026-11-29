#include <Arduino.h>
#include <WiFi.h>
#include "wifi_manager.h"
#include "../../wifi_config.h"
#include "../../secrets.h.example"
namespace {
 bool apActivo = false;
 bool previo = false;
 unsigned long ultimoIntento = 0;
}
void iniciarRed() {
 if (MODO_RED == ModoRed::AP) {
 WiFi.mode(WIFI_AP);
 apActivo = WiFi.softAP(AP_SSID, AP_PASSWORD);
 if (apActivo) {
 Serial.print("AP creado: ");
 Serial.println(AP_SSID);
 Serial.print("IP: ");
 Serial.println(WiFi.softAPIP());
 } else {
 Serial.println("Error creando AP");
 }
 return;
 }
 WiFi.mode(WIFI_STA);
 WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
 ultimoIntento = millis();
 Serial.println("Conectando a la red Wi-Fi...");
}
bool redDisponible() {
 if (MODO_RED == ModoRed::AP) return apActivo;
 return WiFi.status() == WL_CONNECTED;
}
String ipActual() {
 return (MODO_RED == ModoRed::AP)
 ? WiFi.softAPIP().toString()
 : WiFi.localIP().toString();
}
void actualizarRed() {
 if (MODO_RED == ModoRed::AP) return;
 const bool ahora = WiFi.status() == WL_CONNECTED;
 if (ahora && !previo) {
 Serial.print("Wi-Fi conectado. IP: ");
 Serial.println(WiFi.localIP());
 }
 if (!ahora && previo) {
 Serial.println("Wi-Fi desconectado");
 }
 previo = ahora;
 if (!ahora && millis() - ultimoIntento >= 15000UL) {
 ultimoIntento = millis();
 WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
 }
}
