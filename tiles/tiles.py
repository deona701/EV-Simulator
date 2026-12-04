from email.utils import parsedate_to_datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from time import time
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen
import json
import re

TILES_DIR = Path(__file__).resolve().parent / "tiles"
TILES_DIR.mkdir(parents=True, exist_ok=True)
UPSTREAM = "https://tile.openstreetmap.org"
USER_AGENT = "EV_Simulator/1.0"
DEFAULT_TTL = 7 * 24 * 60 * 60


class TileHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        match = re.fullmatch(r"/(\d+)/(\d+)/(\d+)\.png", self.path)
        if match is None:
            self.send_error(404, "Tile not found")
            return

        zoom, x, y = map(int, match.groups())
        if zoom > 19 or x >= 2 ** zoom or y >= 2 ** zoom:
            self.send_error(404, "Tile outside supported range")
            return

        tile_path = TILES_DIR / str(zoom) / str(x) / f"{y}.png"
        metadata_path = tile_path.with_suffix(".json")
        metadata = self._read_metadata(metadata_path)
        if tile_path.is_file() and time() - tile_path.stat().st_mtime < metadata.get("ttl", DEFAULT_TTL):
            self._send_tile(tile_path)
            return

        headers = {"User-Agent": USER_AGENT}
        if metadata.get("etag"):
            headers["If-None-Match"] = metadata["etag"]
        if metadata.get("last_modified"):
            headers["If-Modified-Since"] = metadata["last_modified"]

        try:
            request = Request(f"{UPSTREAM}/{zoom}/{x}/{y}.png", headers=headers)
            with urlopen(request, timeout=12) as response:
                if response.headers.get_content_type() != "image/png":
                    self.send_error(502, "Tile service returned an unexpected format")
                    return
                tile_data = response.read()
                response_headers = response.headers
            tile_path.parent.mkdir(parents=True, exist_ok=True)
            tile_path.write_bytes(tile_data)
            metadata = self._metadata_from_headers(response_headers)
            metadata_path.write_text(json.dumps(metadata))
        except HTTPError as error:
            if error.code == 304 and tile_path.is_file():
                tile_path.touch()
                self._send_tile(tile_path)
                return
            self.send_error(error.code, "OpenStreetMap tile unavailable")
            return
        except (URLError, TimeoutError, OSError) as error:
            self.send_error(502, f"Could not retrieve map tile: {error}")
            return

        self._send_tile(tile_path)

    @staticmethod
    def _read_metadata(path):
        try:
            return json.loads(path.read_text())
        except (OSError, json.JSONDecodeError):
            return {"ttl": DEFAULT_TTL}

    @staticmethod
    def _metadata_from_headers(headers):
        cache_control = headers.get("Cache-Control", "")
        if "no-store" in cache_control or "no-cache" in cache_control:
            return {"ttl": 0}

        match = re.search(r"(?:^|,)\s*max-age=(\d+)", cache_control)
        ttl = int(match.group(1)) if match else DEFAULT_TTL
        expires = headers.get("Expires")
        if not match and expires:
            try:
                ttl = max(0, int((parsedate_to_datetime(expires).timestamp()) - time()))
            except (TypeError, ValueError, OverflowError):
                ttl = DEFAULT_TTL

        return {
            "ttl": ttl,
            "etag": headers.get("ETag"),
            "last_modified": headers.get("Last-Modified"),
        }

    def _send_tile(self, path):
        tile_data = path.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", "image/png")
        self.send_header("Content-Length", str(len(tile_data)))
        self.end_headers()
        self.wfile.write(tile_data)

    def log_message(self, format, *args):
        pass


if __name__ == "__main__":
    server = ThreadingHTTPServer(("127.0.0.1", 8080), TileHandler)
    print(f"Serving OpenStreetMap tiles through {TILES_DIR}")
    print("Tiles load on demand and are cached using the service's HTTP headers.")
    print("Start the simulator while connected to the internet.")
    server.serve_forever()
