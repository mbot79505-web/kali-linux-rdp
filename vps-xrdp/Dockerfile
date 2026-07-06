FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

# Update and install only what's needed — lightweight desktop (LXDE)
RUN apt-get update && apt-get install -y --no-install-recommends \
    xrdp \
    lxde-core \
    lxsession \
    lxterminal \
    lxrandr \
    xorg \
    dbus-x11 \
    sudo \
    curl \
    wget \
    nano \
    net-tools \
    policykit-1 \
    firefox-esr \
    fonts-liberation \
    x11-xserver-utils \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Set root password (change this before using in production!)
RUN echo "root:root" | chpasswd

# Allow root to use X11
RUN sed -i 's/^allowed_users=.*/allowed_users=anybody/' /etc/X11/Xwrapper.config \
    || echo "allowed_users=anybody" >> /etc/X11/Xwrapper.config

# Set LXDE as the default desktop session
RUN echo "startlxde" > /root/.xsession && chmod 700 /root/.xsession

# Generate machine-id for dbus
RUN mkdir -p /var/run/dbus && dbus-uuidgen > /var/lib/dbus/machine-id

# Optimize XRDP for speed and stability
RUN sed -i \
    -e 's/crypt_level=high/crypt_level=none/' \
    -e 's/security_layer=negotiate/security_layer=rdp/' \
    -e 's/max_bpp=32/max_bpp=16/' \
    -e 's/#xserverbpp=24/xserverbpp=16/' \
    -e 's/tcp_nodelay=0/tcp_nodelay=1/' \
    -e 's/#tcp_keepalive=1/tcp_keepalive=1/' \
    /etc/xrdp/xrdp.ini

# Set LXDE startwm
RUN printf '#!/bin/sh\nexec startlxde\n' > /etc/xrdp/startwm.sh && chmod +x /etc/xrdp/startwm.sh

# Give xrdp access to ssl certs
RUN adduser xrdp ssl-cert

# Create a normal user (safer than root for desktop use)
RUN useradd -m -s /bin/bash user && echo "user:user" | chpasswd && \
    echo "startlxde" > /home/user/.xsession && chmod 700 /home/user/.xsession && \
    chown user:user /home/user/.xsession

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 3389

CMD ["/start.sh"]
