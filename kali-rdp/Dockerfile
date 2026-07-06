FROM kalilinux/kali-rolling

ENV DEBIAN_FRONTEND=noninteractive
ENV VNC_USER=kali
ENV PASSWORD=kali
ENV DISPLAY=:1

# Install all packages in one layer
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Desktop (lightweight LXDE)
    lxde-core \
    lxterminal \
    lxrandr \
    pcmanfm \
    # Display / VNC
    xorg \
    xvfb \
    x11vnc \
    x11-utils \
    dbus-x11 \
    x11-xserver-utils \
    # RDP
    xrdp \
    # noVNC (browser desktop)
    novnc \
    websockify \
    # Web server
    nginx \
    # Process manager
    supervisor \
    # Kali tools (lightweight — not metapackage)
    nmap \
    sqlmap \
    nikto \
    curl \
    # Utilities
    sudo \
    wget \
    nano \
    git \
    net-tools \
    procps \
    fonts-liberation \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Create user with sudo access
RUN useradd -m -s /bin/bash kali && \
    echo "kali:${PASSWORD}" | chpasswd && \
    usermod -aG sudo kali && \
    echo "kali ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# LXDE as default session
RUN echo "startlxde" > /home/kali/.xsession && \
    chmod 700 /home/kali/.xsession && \
    chown kali:kali /home/kali/.xsession && \
    echo "startlxde" > /root/.xsession && \
    chmod 700 /root/.xsession

# XRDP: optimize for speed
RUN adduser xrdp ssl-cert 2>/dev/null || true && \
    sed -i \
        -e 's/crypt_level=high/crypt_level=none/' \
        -e 's/security_layer=negotiate/security_layer=rdp/' \
        -e 's/max_bpp=32/max_bpp=16/' \
        -e 's/#xserverbpp=24/xserverbpp=16/' \
        -e 's/tcp_nodelay=0/tcp_nodelay=1/' \
        -e 's/#tcp_keepalive=1/tcp_keepalive=1/' \
        /etc/xrdp/xrdp.ini && \
    printf '#!/bin/sh\nexec startlxde\n' > /etc/xrdp/startwm.sh && \
    chmod +x /etc/xrdp/startwm.sh

# Allow all users to start X
RUN sed -i 's/^allowed_users=.*/allowed_users=anybody/' /etc/X11/Xwrapper.config \
    2>/dev/null || echo "allowed_users=anybody" >> /etc/X11/Xwrapper.config

# dbus machine id
RUN mkdir -p /var/run/dbus && \
    dbus-uuidgen > /var/lib/dbus/machine-id 2>/dev/null || true

# noVNC: ensure correct symlink
RUN ln -sf /usr/share/novnc/vnc.html /usr/share/novnc/index.html 2>/dev/null || true

# Copy configs
COPY supervisord.conf /etc/supervisor/conf.d/kali.conf
COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY index.html /var/www/html/index.html
COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 3389

CMD ["/start.sh"]
