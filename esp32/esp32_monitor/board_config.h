#pragma once
#if defined(CONFIG_IDF_TARGET_ESP32S3)
 constexpr int PIN_POT_1 = 4; // ADC1
 constexpr int PIN_POT_2 = 5; // ADC1, opcional
 constexpr int PIN_DHT = 16;
 constexpr int PIN_TRIG = 17;
 constexpr int PIN_ECHO = 18;
#elif defined(CONFIG_IDF_TARGET_ESP32)
 constexpr int PIN_POT_1 = 34; // ADC1
 constexpr int PIN_POT_2 = 35; // ADC1, opcional
 constexpr int PIN_DHT = 4;
 constexpr int PIN_TRIG = 27;
 constexpr int PIN_ECHO = 26;
#else
 #error "Seleccionar ESP32 clasico o ESP32-S3"
#endif