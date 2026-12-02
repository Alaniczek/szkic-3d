"""Lokalny serwer podgladow 3D (tylko 127.0.0.1) z naglowkami CORS + Private Network Access,
zeby strone mogla wczytac osadzona ramka (np. openbot.html_render) albo karta przegladarki.
Uzycie: python -I serwer.py <port> <folder>"""
import functools, http.server, sys

class Obsluga(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Private-Network", "true")
        self.send_header("Access-Control-Allow-Methods", "GET, HEAD, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "*")
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()

    def do_OPTIONS(self):
        self.send_response(204)
        self.end_headers()

    def log_message(self, *a):
        pass

port, folder = int(sys.argv[1]), sys.argv[2]
http.server.ThreadingHTTPServer(("127.0.0.1", port), functools.partial(Obsluga, directory=folder)).serve_forever()
