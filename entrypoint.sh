#!/bin/sh
set -e
# UUID is passed in via the UUID environment variable (set on Crane Cloud).
# Fall back to a fixed placeholder is intentionally NOT done: if UUID is
# missing, generate one and print it so the deployment log shows it.
if [ -z "$UUID" ]; then
  UUID=$(cat /proc/sys/kernel/random/uuid)
  echo "UUID env not set, generated: $UUID"
fi
# Listen port: platforms like Render inject $PORT; default 8080 (Crane).
PORT="${PORT:-8080}"
cat > /usr/local/bin/xray/config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "listen": "0.0.0.0",
      "port": $PORT,
      "protocol": "vless",
      "settings": {
        "clients": [{ "id": "$UUID", "level": 0 }],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "security": "none",
        "wsSettings": { "path": "/tk-rail" }
      },
      "sniffing": { "enabled": true, "destOverride": ["http", "tls"] }
    }
  ],
  "outbounds": [{ "protocol": "freedom", "tag": "direct" }]
}
EOF
exec /usr/local/bin/xray/xray run -config /usr/local/bin/xray/config.json
