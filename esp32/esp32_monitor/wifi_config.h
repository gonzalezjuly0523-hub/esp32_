#pragma once
enum class ModoRed { STA, AP };
// Elegir UNA modalidad y volver a cargar el firmware:
constexpr ModoRed MODO_RED = ModoRed::STA;
// Para AP, sustituir STA por AP en la línea anterior.
