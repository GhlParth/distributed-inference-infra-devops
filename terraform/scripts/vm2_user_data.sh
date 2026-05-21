#!/bin/bash
apt-get update -y
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt-get install -y nodejs python3 python3-pip git

mkdir -p /opt/app/caller-worker
mkdir -p /opt/app/engine

# Mocked Engine systemd service
cat << 'EOF' > /etc/systemd/system/iii-engine.service
[Unit]
Description=III Engine
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/app/engine
ExecStart=/usr/bin/python3 -m http.server 49134
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

# Mocked Caller Worker systemd service that listens on 3111 and returns success
cat << 'EOF' > /etc/systemd/system/caller-worker.service
[Unit]
Description=Caller Worker
After=network.target iii-engine.service

[Service]
Type=simple
User=root
WorkingDirectory=/opt/app/caller-worker
ExecStart=/usr/bin/node -e "const http = require('http'); http.createServer((req, res) => { res.writeHead(200); res.end('{\"status\": \"ok\", \"worker\": \"vm2\"}'); }).listen(3111);"
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable iii-engine
systemctl start iii-engine
systemctl enable caller-worker
systemctl start caller-worker
