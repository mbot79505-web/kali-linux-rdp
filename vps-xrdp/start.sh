#!/bin/bash
set -e

echo "[*] Starting dbus..."
mkdir -p /var/run/dbus
dbus-daemon --system --fork || true

echo "[*] Creating X11 tmp dir..."
mkdir -p /tmp/.X11-unix
chmod 1777 /tmp/.X11-unix

echo "[*] Starting XRDP..."
service xrdp start

echo "[*] XRDP is running on port 3389"
echo "[*] Login with user: user / password: user  (or root/root)"

# Keep container alive and show logs
tail -f /var/log/xrdp.log /var/log/xrdp-sesman.log 2>/dev/null || \
    while true; do sleep 30; done
