#!/bin/bash
apt-get update -y
apt-get install -y nginx

cat << 'EOF' > /etc/nginx/sites-available/default
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    server_name _;

    location /v1/chat/completions {
        proxy_pass http://${vm2_private_ip}:3111;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $${http_upgrade};
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $${host};
        proxy_cache_bypass $${http_upgrade};
    }
}
EOF

systemctl restart nginx
systemctl enable nginx