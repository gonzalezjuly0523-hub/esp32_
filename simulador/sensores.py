"""Lectores simulados; agregar un sensor solo requiere registrarlo aquí."""
from dataclasses import dataclass
from random import uniform
from typing import Callable

@dataclass(frozen=True)

class Sensor:
    sensor_id: str
    unit: str
    read: Callable[[], float]

def leer_temperatura() -> float:
    return round(uniform(21.0, 29.0), 1)

def leer_humedad() -> float:
    return round(uniform(35.0, 75.0), 1)

def leer_distancia() -> float:
    return round(uniform(10.0, 120.0), 1)

def leer_potenciometro() -> float:
    return round(uniform(0.0, 100.0), 1)

def leer_luminosidad() -> float:
    return round(uniform(0.0, 100.0), 1)

SENSORES: tuple[Sensor, ...] = (
 Sensor("temp_01", "°C", leer_temperatura),
 Sensor("hum_01", "%", leer_humedad),
 Sensor("dist_01", "cm", leer_distancia),
 Sensor("pot_01", "%", leer_potenciometro),
 Sensor("luz_01", "%", leer_luminosidad),
)