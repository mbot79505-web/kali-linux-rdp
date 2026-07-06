# 🐉 Kali Linux RDP — Railway Ready

Full Kali Linux desktop accessible via:
- 🌐 **Browser** (noVNC) — works on mobile too, no app needed
- 🖥️ **Windows RDP App** — Microsoft Remote Desktop

---

## 🚀 Deploy on Railway (3 Steps)

### Step 1 — New Project banao
1. [railway.app](https://railway.app) pe jao → **New Project**
2. **Deploy from GitHub repo** choose karo
3. Ye folder push karo GitHub pe (ya "Deploy from Docker" use karo)

### Step 2 — Environment Variables set karo
Railway Dashboard → Variables:
```
PASSWORD=TumharaStrongPassword
```

### Step 3 — Deploy!
- Browser desktop: `https://your-app.railway.app/desktop`  ← **Free plan pe bhi kaam karta hai!**
- Landing page: `https://your-app.railway.app`

---

## 🖥️ Windows RDP App ke liye (TCP Proxy)

Railway Pro plan chahiye:
1. Dashboard → Settings → Networking → **Add TCP Proxy**
2. Port `3389` daalo
3. Jo hostname:port mile woh RDP client mein daalo
4. Login: `kali` / `<tumhara-password>`

---

## 📁 Files

| File | Kya karta hai |
|---|---|
| `Dockerfile` | Kali + LXDE + XRDP + noVNC setup |
| `supervisord.conf` | Sab services manage karta hai |
| `nginx.conf.template` | Web server config |
| `index.html` | Sundar landing page |
| `start.sh` | Entry point |

---

## ⚡ Performance

- **LXDE desktop** — XFCE4 se ~400MB RAM kam
- **16-bit color** — faster RDP rendering
- **TCP NoDelay on** — low latency
- **noVNC quality=6** — browser mein best balance

---

## 🔧 Customization

### Password badlo
Railway Variables mein:
```
PASSWORD=ApnaStrongPassword123
```

### Kali tools add karo (Dockerfile mein)
```dockerfile
RUN apt-get install -y kali-tools-web    # Web testing tools
RUN apt-get install -y kali-tools-crypto # Crypto tools
```

---

## ⚠️ Important

- Default password `kali` hai — **production mein zaroor badlo**
- Browser desktop Railway free plan pe kaam karta hai
- Windows RDP app ke liye Railway Pro ($5/month) chahiye (TCP Proxy)
