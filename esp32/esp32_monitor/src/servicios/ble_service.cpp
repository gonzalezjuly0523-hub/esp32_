#include <Arduino.h>
#include <NimBLEDevice.h>
#include "ble_service.h"
namespace {
const char* UUID_SERVICIO =
"19b10000-e8f2-537e-4f6c-d104768a1214";
const char* UUID_DATOS =
"19b10001-e8f2-537e-4f6c-d104768a1214";
NimBLEServer* servidorBle = nullptr;
NimBLECharacteristic* caracteristica = nullptr;
String tramaPendiente;
size_t posicion = 0;
unsigned long ultimoFragmento = 0;
constexpr size_t FRAGMENTO_MAX = 20;
constexpr unsigned long PAUSA_MS = 40;
}
void iniciarBle() {
NimBLEDevice::init("ESP32_TDAW_BLE");
servidorBle = NimBLEDevice::createServer();
servidorBle->advertiseOnDisconnect(true);
NimBLEService* servicio =
servidorBle->createService(UUID_SERVICIO);
caracteristica = servicio->createCharacteristic(
UUID_DATOS, NIMBLE_PROPERTY::NOTIFY);
servicio->start();
NimBLEAdvertising* anuncios = NimBLEDevice::getAdvertising();
anuncios->enableScanResponse(true);
anuncios->addServiceUUID(UUID_SERVICIO);
anuncios->setName("ESP32_TDAW_BLE");
anuncios->start();
Serial.println("BLE listo: ESP32_TDAW_BLE");
}
bool clienteBleConectado() {
return servidorBle != nullptr &&
servidorBle->getConnectedCount() > 0;
}
void prepararTramaBle(const String& mensajeJson) {
if (!clienteBleConectado() || !tramaPendiente.isEmpty()) return;
tramaPendiente = mensajeJson + "\n";
posicion = 0;
}
void atenderBle() {
if (!clienteBleConectado() || caracteristica == nullptr) {
tramaPendiente = "";
posicion = 0;
return;
}
if (tramaPendiente.isEmpty()) return;
if (millis() - ultimoFragmento < PAUSA_MS) return;
const size_t restantes = tramaPendiente.length() - posicion;
const size_t longitud = restantes < FRAGMENTO_MAX
? restantes : FRAGMENTO_MAX;
const uint8_t* datos = reinterpret_cast<const uint8_t*>(
tramaPendiente.c_str()) + posicion;
caracteristica->setValue(datos, longitud);
caracteristica->notify();
posicion += longitud;
ultimoFragmento = millis();
if (posicion >= tramaPendiente.length()) {
tramaPendiente = "";
posicion = 0;
}
}