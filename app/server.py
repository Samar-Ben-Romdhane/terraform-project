#!/usr/bin/env python3
"""Small demo web application (Python standard library only, nothing to install).

GET /            HTML page showing which server answered
GET /health      plain "ok" (handy for a quick manual check)
GET /api/info    the same information as JSON

Settings come from environment variables (set by the systemd unit, see the compute module):
APP_PORT, APP_NAME, APP_VERSION.
"""
import hashlib
import json
import os
import socket
import threading
import time
import urllib.request
from html import escape
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = int(os.environ.get("APP_PORT", "8080"))
APP_NAME = os.environ.get("APP_NAME", "demo")
APP_VERSION = os.environ.get("APP_VERSION", "dev")

STARTED = time.time()
HOSTNAME = socket.gethostname()
_lock = threading.Lock()
_requests = 0  # counted per instance: instances do not share it


def read_metadata():
    """Instance ID and Availability Zone from the instance metadata service (IMDSv2)."""
    base = "http://169.254.169.254/latest"
    try:
        req = urllib.request.Request(
            base + "/api/token",
            method="PUT",
            headers={"X-aws-ec2-metadata-token-ttl-seconds": "60"},
        )
        token = urllib.request.urlopen(req, timeout=2).read().decode()
        values = {}
        for key, path in (("instance_id", "instance-id"), ("availability_zone", "placement/availability-zone")):
            req = urllib.request.Request(
                base + "/meta-data/" + path,
                headers={"X-aws-ec2-metadata-token": token},
            )
            values[key] = urllib.request.urlopen(req, timeout=2).read().decode()
        return values
    except Exception:
        return {"instance_id": "unknown", "availability_zone": "unknown"}


METADATA = read_metadata()


def info():
    return {
        "app": APP_NAME,
        "version": APP_VERSION,
        "hostname": HOSTNAME,
        "instance_id": METADATA["instance_id"],
        "availability_zone": METADATA["availability_zone"],
        "uptime_seconds": int(time.time() - STARTED),
        "requests_served": _requests,
    }


PAGE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>__APP__</title>
<style>
  body { margin: 0; font-family: system-ui, sans-serif; background: #f4f6f8; color: #1b2733; }
  header { background: __COLOR__; color: #fff; padding: 2rem 1.5rem; }
  header h1 { margin: 0 0 .25rem; font-size: 1.8rem; }
  header p { margin: 0; opacity: .9; }
  main { max-width: 40rem; margin: 1.5rem auto; padding: 0 1rem; }
  .card { background: #fff; border-radius: .6rem; padding: 1rem 1.25rem; box-shadow: 0 1px 4px rgba(0,0,0,.12); }
  dl { display: grid; grid-template-columns: max-content 1fr; gap: .5rem 1.25rem; margin: 0; }
  dt { font-weight: 600; color: #5b6b7a; }
  dd { margin: 0; font-family: ui-monospace, monospace; word-break: break-all; }
  .hint { margin-top: 1rem; color: #5b6b7a; font-size: .9rem; }
</style>
</head>
<body>
<header>
  <h1>__APP__</h1>
  <p>Version __VERSION__</p>
</header>
<main>
  <div class="card">
    <dl>
      <dt>Host</dt><dd>__HOST__</dd>
      <dt>Instance</dt><dd>__INSTANCE__</dd>
      <dt>Availability Zone</dt><dd>__AZ__</dd>
      <dt>Uptime</dt><dd>__UPTIME__ s</dd>
      <dt>Requests served</dt><dd>__REQUESTS__</dd>
    </dl>
  </div>
  <p class="hint">Refresh the page: the load balancer may send you to another server (the colour changes with the instance).</p>
</main>
</body>
</html>
"""


def render_page(data):
    # The accent colour is derived from the instance ID: each server has its own colour.
    hue = int(hashlib.md5(data["instance_id"].encode()).hexdigest(), 16) % 360
    values = {
        "__APP__": data["app"],
        "__VERSION__": data["version"],
        "__HOST__": data["hostname"],
        "__INSTANCE__": data["instance_id"],
        "__AZ__": data["availability_zone"],
        "__UPTIME__": str(data["uptime_seconds"]),
        "__REQUESTS__": str(data["requests_served"]),
    }
    page = PAGE.replace("__COLOR__", "hsl(%d, 55%%, 38%%)" % hue)
    for key, value in values.items():
        page = page.replace(key, escape(value))
    return page


class Handler(BaseHTTPRequestHandler):
    server_version = "demoapp"
    sys_version = ""

    def _send(self, status, body, content_type):
        data = body.encode()
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        global _requests
        path = self.path.split("?", 1)[0]
        # Load balancer health checks are not counted as visits.
        if not self.headers.get("User-Agent", "").startswith("ELB-HealthChecker"):
            with _lock:
                _requests += 1
        if path == "/":
            self._send(200, render_page(info()), "text/html; charset=utf-8")
        elif path == "/health":
            self._send(200, "ok\n", "text/plain; charset=utf-8")
        elif path == "/api/info":
            self._send(200, json.dumps(info(), indent=2) + "\n", "application/json")
        else:
            self._send(404, "not found\n", "text/plain; charset=utf-8")

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args), flush=True)


if __name__ == "__main__":
    server = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)
    print("listening on port %d" % PORT, flush=True)
    server.serve_forever()
