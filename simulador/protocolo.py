"""Contrato JSON compartido con el firmware ESP32."""
import math
import time
from sensores import SENSORES

def construir_respuesta() -> dict:
    lecturas = []
    for sensor in SENSORES:
        valor = float(sensor.read())
        if not math.isfinite(valor):
            continue
        lecturas.append({
            "sensor_id": sensor.sensor_id,
            "value": valor,
            "unit": sensor.unit,
        })
    return {
        "device": "simulador_01",
        "timestamp_ms": int(time.monotonic() * 1000),
        "readings": lecturas,
    }