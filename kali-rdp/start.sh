#!/bin/bash
set -e

# Default port for Railway
export PORT=${PORT:-8080}

echo "╔══════════════════════════════════════╗"
echo "║     Kali Linux RDP — Starting...     ║"
echo "╚══════════════════════════════════════╝"
echo ""
echo "  Browser Desktop → http://0.0.0.0:${PORT}/desktop"
echo "  Windows RDP App → port 3389 (Railway TCP Proxy)"
echo "  User: kali | Pass: ${PASSWORD:-kali}"
echo ""

# Change password if env var is set
if [ -n "$PASSWORD" ]; then
    echo "kali:${PASSWORD}" | chpasswd
    echo "root:${PASSWORD}" | chpasswd
fi

# Setup dirs
mkdir -p /var/log/supervisor /tmp/.X11-unix
chmod 1777 /tmp/.X11-unix

# Generate nginx config from template (sed - no envsubst needed)
sed "s/\${PORT}/$PORT/g" /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# Start all services via supervisor
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/kali.conf
