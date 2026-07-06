FROM kalilinux/kali-rolling

ENV DEBIAN_FRONTEND=noninteractive
ENV USER=kali
ENV PASSWORD=kali
ENV RESOLUTION=1280x720x16
ENV DISPLAY=:1

# Install everything in one layer for smaller image
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Desktop
    lxde-core \
    lxterminal \
    lxrandr \
    pcmanfm \
    # Display
    xorg \
    xvfb \
    x11vnc \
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
    # Kali tools (basic)
    kali-tools-top10 \
    # Utilities
    sudo \
    curl \
    wget \
    nano \
    git \
    net-tools \
    python3 \
    python3-pip \
    fonts-liberation \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Create user with sudo access
RUN useradd -m -s /bin/bash ${USER} && \
    echo "${USER}:${PASSWORD}" | chpasswd && \
    usermod -aG sudo ${USER} && \
    echo "${USER} ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# LXDE as default session for both user and root
RUN echo "startlxde" > /home/${USER}/.xsession && \
    chmod 700 /home/${USER}/.xsession && \
    chown ${USER}:${USER} /home/${USER}/.xsession

RUN echo "startlxde" > /root/.xsession && chmod 700 /root/.xsession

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

# X11 wrapper — allow all users
RUN sed -i 's/^allowed_users=.*/allowed_users=anybody/' /etc/X11/Xwrapper.config \
    2>/dev/null || echo "allowed_users=anybody" >> /etc/X11/Xwrapper.config

# dbus machine id
RUN mkdir -p /var/run/dbus && \
    dbus-uuidgen > /var/lib/dbus/machine-id 2>/dev/null || true

# Copy configs
COPY supervisord.conf /etc/supervisor/conf.d/kali.conf
COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY index.html /var/www/html/index.html
COPY start.sh /start.sh
RUN chmod +x /start.sh

# noVNC: make sure it's accessible
RUN ln -sf /usr/share/novnc/vnc.html /usr/share/novnc/index.html 2>/dev/null || true

EXPOSE 3389

CMD ["/start.sh"]
