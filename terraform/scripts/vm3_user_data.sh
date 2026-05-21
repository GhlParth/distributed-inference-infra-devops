#!/bin/bash
apt-get update -y
apt-get install -y python3 python3-pip git

mkdir -p /opt/app/inference-worker

cat << 'EOF' > /etc/systemd/system/inference-worker.service
[Unit]
Description=Inference Worker
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/app/inference-worker
# We mock the connection to VM2's RPC websocket port by pinging it via curl
ExecStart=/usr/bin/python3 -c "import urllib.request, time; \
while True: \
  try: \
    urllib.request.urlopen('http://${vm2_private_ip}:49134', timeout=2); \
    print('Connected to VM2 engine'); \
  except Exception as e: \
    print('Failed to connect', e); \
  time.sleep(10)"
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable inference-worker
systemctl start inference-worker
