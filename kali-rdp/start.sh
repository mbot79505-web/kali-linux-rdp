#!/bin/bash
# No set -e — individual failures shouldn't kill the container

export PORT=${PORT:-8080}
export PASSWORD=${PASSWORD:-kali}

echo "╔══════════════════════════════════════╗"
echo "║     Kali Linux RDP — Starting...     ║"
echo "╚══════════════════════════════════════╝"
echo ""
echo "  Browser Desktop → http://0.0.0.0:${PORT}/desktop"
echo "  Windows RDP App → port 3389 (Railway TCP Proxy)"
echo "  User: kali | Pass: ${PASSWORD}"
echo ""

# Update passwords from env var (safe fallback)
echo "kali:${PASSWORD}" | chpasswd 2>/dev/null || true
echo "root:${PASSWORD}" | chpasswd 2>/dev/null || true

# Setup required dirs
mkdir -p /var/log/supervisor /tmp/.X11-unix /var/run/dbus
chmod 1777 /tmp/.X11-unix

# Start dbus (needed by LXDE)
dbus-daemon --system --fork 2>/dev/null || true

# Start Xvfb FIRST and wait for it to be ready
# This fixes the race condition where LXDE/x11vnc start before display exists
echo "[*] Starting Xvfb display :1 ..."
Xvfb :1 -screen 0 1280x720x16 -ac +extension GLX +render -noreset &
XVFB_PID=$!

# Wait up to 15 seconds for display :1 to be ready
for i in $(seq 1 30); do
    if xdpyinfo -display :1 >/dev/null 2>&1; then
        echo "[*] Display :1 is ready!"
        break
    fi
    sleep 0.5
done

if ! xdpyinfo -display :1 >/dev/null 2>&1; then
    echo "[!] WARNING: Xvfb may not be fully ready, continuing anyway..."
fi

# Generate nginx config
sed "s/\${PORT}/$PORT/g" /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

echo "[*] Starting all services via supervisor..."
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/kali.conf
