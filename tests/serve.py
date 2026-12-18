"""Serve only the exported build on loopback. Run with Python 3.10+."""
import argparse
import http.server
from pathlib import Path
from urllib.parse import urlsplit
from urllib.request import urlopen
import webbrowser

WEB = Path(__file__).resolve().parents[1] / "build" / "web"
ENTRY = "index.html"
PORT = 8716


class Handler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map,
                      ".wasm": "application/wasm", ".pck": "application/octet-stream"}

    def send_head(self):
        path = urlsplit(self.path).path
        if path == "/":
            self.path = "/" + ENTRY
        elif not path.startswith("/index.") or "/" in path[1:] or "%" in path or "\\" in path:
            return self.send_error(404)
        return super().send_head()

    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--open", action="store_true")
    args = parser.parse_args()
    if not all((WEB / ("index." + ext)).is_file() for ext in ("html", "js", "wasm", "pck")):
        raise SystemExit("Missing Web build. Export preset Web to build/web/index.html first.")
    url = f"http://127.0.0.1:{PORT}/"
    handler = lambda *a, **k: Handler(*a, directory=str(WEB), **k)
    try:
        server = http.server.ThreadingHTTPServer(("127.0.0.1", PORT), handler)
    except OSError:
        if not args.open:
            raise
        with urlopen(url + "index.pck", timeout=2) as response:
            if response.read((WEB / "index.pck").stat().st_size + 1) != (WEB / "index.pck").read_bytes():
                raise SystemExit("Port 8716 is serving a different build.")
        webbrowser.open(url)
        raise SystemExit(0)
    with server:
        print(url, flush=True)
        if args.open:
            webbrowser.open(url)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
