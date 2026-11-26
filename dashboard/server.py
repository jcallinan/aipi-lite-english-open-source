#!/usr/bin/env python3
"""Tiny local dashboard for the xiaozhi server. Standard library only.

    python dashboard/server.py            # http://127.0.0.1:8080
    python dashboard/server.py --port 9000 --host 0.0.0.0   # LAN-visible, no auth!

It shows container state, endpoint health, Ollama models and the latest server
log lines. It never reads server/data/.config.yaml, so no API keys are exposed.
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import time
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HERE = Path(__file__).resolve().parent
CONTAINER = "xiaozhi-esp32-server"
OTA_URL = "http://127.0.0.1:8003/xiaozhi/ota/"
OLLAMA_URL = "http://127.0.0.1:11434/api/tags"
ANSI = re.compile(r"\x1b\[[0-9;]*m")


def find_docker():
    exe = shutil.which("docker")
    if exe:
        return exe
    win = Path(os.environ.get("ProgramFiles", r"C:\Program Files")) / "Docker/Docker/resources/bin/docker.exe"
    return str(win) if win.exists() else None


DOCKER = find_docker()


def run(args, timeout=8):
    try:
        p = subprocess.run(args, capture_output=True, text=True, encoding="utf-8",
                           errors="replace", timeout=timeout)
        return p.returncode, (p.stdout or "") + (p.stderr or "")
    except Exception as e:  # noqa: BLE001
        return 1, str(e)


def http_get(url, timeout=3):
    t0 = time.time()
    try:
        with urllib.request.urlopen(url, timeout=timeout) as r:
            return True, r.read().decode("utf-8", "replace"), int((time.time() - t0) * 1000)
    except Exception as e:  # noqa: BLE001
        return False, str(e), None


def status():
    out = {"time": time.strftime("%H:%M:%S"), "docker": bool(DOCKER)}

    c = {"state": "unknown", "started": None}
    if DOCKER:
        rc, txt = run([DOCKER, "inspect", "-f", "{{.State.Status}}|{{.State.StartedAt}}", CONTAINER])
        if rc == 0 and "|" in txt:
            state, started = txt.strip().split("|", 1)
            c = {"state": state, "started": started}
        else:
            c = {"state": "missing", "started": None}
    out["container"] = c

    ok, body, ms = http_get(OTA_URL)
    ws = re.search(r"ws://\S+", body) if ok else None
    out["ota"] = {"ok": ok, "ms": ms, "websocket": ws.group(0) if ws else None}

    ok, body, ms = http_get(OLLAMA_URL)
    models = []
    if ok:
        try:
            models = [m["name"] for m in json.loads(body).get("models", [])]
        except Exception:  # noqa: BLE001
            pass
    out["ollama"] = {"ok": ok, "ms": ms, "models": models}

    lines = []
    if DOCKER:
        rc, txt = run([DOCKER, "logs", "--tail", "120", CONTAINER], timeout=10)
        lines = [ANSI.sub("", l)[:400] for l in txt.splitlines() if l.strip()]
    out["logs"] = lines
    return out


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *a):  # quiet
        pass

    def _send(self, code, ctype, data):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):  # noqa: N802
        if self.path.split("?")[0] == "/api/status":
            self._send(200, "application/json", json.dumps(status()).encode())
        elif self.path.split("?")[0] in ("/", "/index.html"):
            self._send(200, "text/html; charset=utf-8", (HERE / "index.html").read_bytes())
        else:
            self._send(404, "text/plain", b"not found")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=8080)
    a = ap.parse_args()
    if not DOCKER:
        print("warning: docker CLI not found; container and log panels will be empty")
    print(f"Dashboard on http://{a.host}:{a.port}  (Ctrl+C to stop)")
    ThreadingHTTPServer((a.host, a.port), Handler).serve_forever()


if __name__ == "__main__":
    main()
