import json
import sys
import threading
import unittest
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from servidor import Handler, ThreadingHTTPServer # noqa: E402

class TestServidor(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
        cls.port = cls.server.server_address[1]
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()
    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.thread.join(timeout=2)
        cls.server.server_close()
    def url(self, path):
        return f"http://127.0.0.1:{self.port}{path}"
    
    def test_sensores_estructura(self):
        with urlopen(self.url("/sensores"), timeout=3) as r:
            self.assertEqual(r.status, 200)
            self.assertEqual(r.headers["Access-Control-Allow-Origin"], "*")
            datos = json.load(r)
        self.assertIsInstance(datos["timestamp_ms"], int)
        self.assertGreaterEqual(len(datos["readings"]), 1)
        self.assertEqual(set(datos["readings"][0]), {"sensor_id", "value", "unit"})
    def test_health(self):
        with urlopen(self.url("/health"), timeout=3) as r:
            self.assertEqual(json.load(r)["status"], "ok")
    def test_ruta_no_encontrada(self):
        with self.assertRaises(HTTPError) as e:
            urlopen(self.url("/sin_ruta"), timeout=3)
            self.assertEqual(e.exception.code, 404)

    def test_opciones_cors(self):
        req = Request(self.url("/sensores"), method="OPTIONS")
        with urlopen(req, timeout=3) as r:
            self.assertEqual(r.status, 204)
            self.assertEqual(r.headers["Access-Control-Allow-Origin"], "*")
            
if __name__ == "__main__":
    unittest.main()