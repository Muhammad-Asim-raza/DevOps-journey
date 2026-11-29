#!/bin/bash
# Bootstraps a tiny app listening on :8000 with /health (demo)
set -euo pipefail
dnf install -y python3
mkdir -p /opt/app
cat > /opt/app/app.py << 'PY'
import http.server, json, socket
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = json.dumps({"host": socket.gethostname(), "path": self.path}).encode()
        self.send_response(200); self.send_header("Content-Type","application/json")
        self.send_header("Content-Length", str(len(body))); self.end_headers()
        self.wfile.write(body)
http.server.HTTPServer(("0.0.0.0", 8000), H).serve_forever()
PY
cat > /etc/systemd/system/app.service << 'UNIT'
[Unit]
Description=Demo app
After=network.target
[Service]
ExecStart=/usr/bin/python3 /opt/app/app.py
Restart=always
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now app
