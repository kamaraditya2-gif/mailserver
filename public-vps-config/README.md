# Konfigurasi PUBLIC VPS (172.232.228.53)

File-file di folder ini adalah **template & referensi** config yang harus ada di public VPS.  
Copy dan sesuaikan sesuai kondisi VPS public Anda.

---

## Daftar Service & Port Mapping

| Service | Local Public VPS Port | FRP Remote Port | Domain |
|---------|----------------------|-----------------|--------|
| Marketplace | `127.0.0.1:15580` | — | `daddysgsshop.dpdns.org` |
| Galaxidata Web | `127.0.0.1:18080` | — | `www.galaxidata.com` *(commented)* |
| Galaxy-Data-Web | `127.0.0.1:18085` | — | *(subdomain opsional)* |
| Webmail Roundcube | `127.0.0.1:8090` | — | `mail.galaxidata.com`, `mail.daddysgsshop.dpdns.org` |
| SMTP Submission | `0.0.0.0:587` | `587` | *(direct/tcp)* |
| IMAPS | `0.0.0.0:993` | `993` | *(direct/tcp)* |
| SMTPS | `0.0.0.0:465` | `465` | *(direct/tcp)* |
| frps | `0.0.0.0:7000` | — | *(frp control)* |
| Speedtest App | `0.0.0.0:6088` | `6088` | *(direct/tcp)* |
| SSH Speedtest | `0.0.0.0:6022` | `6022` | *(direct/tcp)* |

---

## 1. FRP Server (frps)

**Lokasi file:** `/opt/frp/frps.toml`

```bash
sudo nano /opt/frp/frps.toml
# Paste isi dari frps.toml di folder ini

# Restart frps
sudo systemctl restart frps
# atau
sudo pkill frps && sudo /opt/frp/frps -c /opt/frp/frps.toml &
```

Pastikan token di `frps.toml` **sama persis** dengan `auth.token` di `/opt/frp/frpc.toml` (server app).

---

## 2. Nginx Reverse Proxy

**Lokasi file:** `/etc/nginx/sites-available/default` (atau pisah per-site)

```bash
# Backup config existing
cp /etc/nginx/sites-available/default /etc/nginx/sites-available/default.bak.$(date +%F)

# Copy config baru
sudo cp /home/webapp/projects/mailserver/public-vps-config/nginx-all.conf /etc/nginx/sites-available/default

# Test & reload
sudo nginx -t
sudo systemctl reload nginx
```

**Catatan SSL:**
- `daddysgsshop.dpdns.org` sudah punya SSL (Let's Encrypt), config sudah include HTTPS.
- `mail.galaxidata.com` dan `mail.daddysgsshop.dpdns.org` saat ini pakai HTTP.  
  Generate cert Let's Encrypt untuk subdomain mail:
  ```bash
  sudo certbot --nginx -d mail.daddysgsshop.dpdns.org
  sudo certbot --nginx -d mail.galaxidata.com
  ```

---

## 3. Firewall / UFW

Port yang **harus dibuka** di public VPS:

```bash
# FRP control
sudo ufw allow 7000/tcp

# Web (HTTP/HTTPS)
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Mail protocols
sudo ufw allow 587/tcp   # SMTP Submission
sudo ufw allow 993/tcp   # IMAP SSL
sudo ufw allow 465/tcp   # SMTPS (optional)
sudo ufw allow 995/tcp   # POP3S (optional)

# Webmail direct (jika tanpa nginx)
sudo ufw allow 8090/tcp

# Speedtest & SSH tunnel
sudo ufw allow 6088/tcp
sudo ufw allow 6022/tcp

# Marketplace & galaxidata (frp tunnel, tidak perlu expose langsung)
# sudo ufw allow 15580/tcp
# sudo ufw allow 18080/tcp
# sudo ufw allow 18085/tcp

# Reload
sudo ufw reload
```

---

## 4. DNS Records (di Domain Provider)

### daddysgsshop.dpdns.org

| Type | Name | Value | Priority |
|------|------|-------|----------|
| A | `@` | `172.232.228.53` | — |
| A | `mail` | `172.232.228.53` | — |
| MX | `@` | `mail.daddysgsshop.dpdns.org` | 10 |
| TXT | `@` | `v=spf1 mx ~all` | — |
| TXT | `mail._domainkey` | *(copy dari `../dkim-daddysgsshop.txt`)* | — |

### galaxidata.com

| Type | Name | Value | Priority |
|------|------|-------|----------|
| A | `mail` | `172.232.228.53` | — |
| MX | `@` | `mail.galaxidata.com` | 10 |
| TXT | `@` | `v=spf1 mx ~all` | — |
| TXT | `mail._domainkey` | *(copy dari `../dkim-galaxidata.txt`)* | — |

> **www.galaxidata.com** belum pointing? Jangan tambah A record dulu sampai siap.

---

## 5. Verifikasi Setelah Setup

```bash
# Cek nginx running
systemctl status nginx

# Cek frps running
systemctl status frps
# atau
ps aux | grep frps

# Cek port listen
ss -tlnp | grep -E ':(80|443|7000|8090|587|993)'

# Cek DNS propagation
dig +short mail.daddysgsshop.dpdns.org
dig +short TXT mail._domainkey.daddysgsshop.dpdns.org

# Cek webmail bisa diakses
curl -I http://mail.daddysgsshop.dpdns.org
curl -I http://mail.galaxidata.com
```

---

## Troubleshooting Public VPS

| Masalah | Solusi |
|---------|--------|
| Nginx error `duplicate upstream` | Cek tidak ada config double di `sites-enabled/` |
| frps tidak listen port 7000 | Cek tidak ada firewall block, cek log frps |
| Certbot gagal | Pastikan DNS A record sudah propagate ke public VPS IP |
| 502 Bad Gateway | Cek frpc di server app running, cek port tunnel match |
