# Debian XRDP — Optimized & Fast 🚀

Original repo: https://github.com/hopingboyz/debianxrdp  
Optimized version: lightweight, faster connection, less RAM usage.

## What Changed (vs. original)

| Feature | Original | Optimized |
|---|---|---|
| Base image | debian:bullseye | debian:bookworm-slim |
| Desktop | XFCE4 + goodies | LXDE (much lighter) |
| Audio | PulseAudio | Removed |
| Wine | Included | Removed |
| Color depth | 32-bit | 16-bit (faster) |
| Encryption | High | None (local/trusted net) |
| TCP NoDelay | Off | On (lower latency) |

**RAM savings: ~400–600 MB less than original**

---

## Build & Run

```bash
# Build the image
docker build -t xrdp-fast .

# Run it
docker run -d \
  -p 3389:3389 \
  --name xrdp-fast \
  --shm-size=512m \
  xrdp-fast
```

## Connect

Use any RDP client (Windows Remote Desktop, Remmina on Linux, Microsoft Remote Desktop on Mac):

- **Host:** `<your-server-ip>:3389`
- **Username:** `user`
- **Password:** `user`

> ⚠️ **Before using in production**, change passwords:
> ```dockerfile
> RUN echo "user:YourStrongPassword" | chpasswd
> RUN echo "root:YourStrongRootPassword" | chpasswd
> ```

---

## Restore Wine (optional)

If you need Wine, add to Dockerfile before the `apt-get clean` line:

```dockerfile
RUN dpkg --add-architecture i386 && apt-get update && \
    apt-get install -y wine wine32
```

## Tips to Make RDP Faster

1. **In your RDP client**, set color to 16-bit, disable wallpaper, disable font smoothing
2. **If on LAN**, encryption is already disabled for speed
3. **Add a swap file** on your VPS if RAM is limited:
   ```bash
   fallocate -l 2G /swapfile && chmod 600 /swapfile
   mkswap /swapfile && swapon /swapfile
   ```
