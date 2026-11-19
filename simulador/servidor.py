"""Servidor sin dependencias externas. Ejecutar: python servidor.py"""
import argparse
from html import parser
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from protocolo import construir_respuesta

class Handler(BaseHTTPRequestHandler):
    def responder(self, codigo: int, datos: dict) -> None:
        cuerpo = json.dumps(datos, ensure_ascii=False).encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(cuerpo)))
        # Solo para laboratorio en una red local de confianza.
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()
        self.wfile.write(cuerpo)

    def do_OPTIONS(self) -> None:
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()
    
    def do_GET(self) -> None:
        ruta = self.path.split("?", 1)[0]
        if ruta == "/sensores":
            self.responder(200, construir_respuesta())
        elif ruta == "/health":
            self.responder(200, {"status": "ok", "device": "simulador_01"})
        else:
            self.responder(404, {"error": "Ruta no encontrada"})
    
def main() -> None:
    parser = argparse.ArgumentParser(description="Simulador HTTP para TDAW")
    parser.add_argument("--host", default="0.0.0.0")
    parser.add_argument("--port", type=int, default=8000)
    args = parser.parse_args()
    server = ThreadingHTTPServer((args.host, args.port), Handler)
    print(f"Servidor activo en http://{args.host}:{args.port}/sensores")
    print("Desde otro dispositivo, usar la IP LOCAL de esta computadora.")
    print("Detener con Ctrl+C. Usar solo en una red de confianza.")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()

if __name__ == "__main__":
    main()