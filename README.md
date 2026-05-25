# Mail Server — Multi Domain Setup

Mail server existing untuk **galaxidata.com** telah diperluas untuk juga menangani domain **daddysgsshop.dpdns.org**.  
Stack: **Docker Mailserver** (Postfix + Dovecot + Rspamd + OpenDKIM) + **Roundcube** webmail.

**Lokasi deploy existing:** `/opt/galaxidata/deploy-galaxidata/docker-compose.yml`

---

## Status Saat Ini

| Domain | Status | Webmail | DKIM |
|--------|--------|---------|------|
| `galaxidata.com` | ✅ Aktif (existing) | `mail.galaxidata.com` | ✅ Done |
| `daddysgsshop.dpdns.org` | ✅ Aktif (baru ditambah) | `mail.daddysgsshop.dpdns.org` | ✅ Done |

---

## Quick Reference

### Start / Restart Mail Server

```bash
cd /opt/galaxidata/deploy-galaxidata
docker compose up -d mail roundcube
```

### Tambah User Email (domain apa saja)

```bash
docker exec galaxi_mail setup email add nama@daddysgsshop.dpdns.org 'PasswordKuat123!'
docker exec galaxi_mail setup email add nama@galaxidata.com 'PasswordKuat123!'
```

### List User

```bash
docker exec galaxi_mail setup email list
```

### Generate DKIM Domain Baru

```bash
docker exec galaxi_mail setup config dkim keysize 2048 domain 'domainbaru.com'
docker exec galaxi_mail cat /tmp/docker-mailserver/opendkim/keys/domainbaru.com/mail.txt
```

### Log Real-time

```bash
docker compose logs -f mail
docker compose logs -f roundcube
```

---

## User Email yang Sudah Dibuat (daddysgsshop)

Lihat file: `daddysgsshop-email-passwords.txt` (permission 600)

- `admin@daddysgsshop.dpdns.org`
- `info@daddysgsshop.dpdns.org`
- `noreply@daddysgsshop.dpdns.org`

> ⚠️ **Segera ganti password default!**

---

## DNS Records

### daddysgsshop.dpdns.org

| Type  | Name              | Value                                    | Priority |
|-------|-------------------|------------------------------------------|----------|
| A     | `mail`            | `172.232.228.53`                         | —        |
| MX    | `@`               | `mail.daddysgsshop.dpdns.org`            | 10       |
| TXT   | `@`               | `"v=spf1 mx ~all"`                       | —        |
| TXT   | `mail._domainkey` | *(lihat `dkim-daddysgsshop.txt`)*        | —        |

### galaxidata.com

| Type  | Name              | Value                                    | Priority |
|-------|-------------------|------------------------------------------|----------|
| A     | `mail`            | `172.232.228.53`                         | —        |
| MX    | `@`               | `mail.galaxidata.com`                    | 10       |
| TXT   | `@`               | `"v=spf1 mx ~all"`                       | —        |
| TXT   | `mail._domainkey` | *(lihat `dkim-galaxidata.txt`)*          | —        |

---

## DKIM Public Keys

### daddysgsshop.dpdns.org

```
mail._domainkey IN TXT "v=DKIM1; h=sha256; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAsxLCNSR7tl1JoYI03hl6jLxG0Z2w8ciTqfXxLDf98vEr1O4wG5OAHKxBH3/IAMHEhu3pGIdN4y3TAfjCdmEr+OLIM0TJ9GK7r4PVvZSpBPv+zEooK4bKg9RL9r5okkLDYWWHESX//jLpVgCtoL7U3RJT/3GKeD9DGsH8COSffsqX03xNUkSjRwhzSvd9y0TtDnhhcjVY2oIUg6+DjqoDdz2g1r8WEc7ST5fh7vZhuMTrMgE0bJlscZRy4/s9VO6CcWBgj41KMhbgAcD3Z1uKDMeeuZ9ev/7eX1629EVJUdKnBH/vFwel3/8rfUh7QpxNpY66RbinGoQaJobulPF7EwIDAQAB"
```

### galaxidata.com

```
mail._domainkey IN TXT "v=DKIM1; h=sha256; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAtvtLyp4pMxEsl+H73as4vTxj7i/e4qv1cfiX0Zf47W4OTE6RCuOw3XekW4NW0cvuTwyu5EH7Nc/EkEejyFpyiGheSeBuNNPIOFNw7y6FfnjwN6+Wthdfw8uORDMBv/NeX+CYLZ2bpK77LiZMC8rsc8QCDDWfnwex2N4chQO/FVIINJxTzyT40TfLQv4iuqEisi+MqkqjbzMpEUflIl/7KfxJ44YoYFYP8MZrB3j0M2mwJT+ZgijoZViytQZmY9iuHQ5fpraoMDv0v4aij1dwEaJ98dwR8WtIC0uu7k7rt/ir2NNR91TtO0kaySq15XPoC4g8tm5k0rm+lKr0XwOahQIDAQAB"
```

---

## FRP / Port Forwarding

File konfigurasi FRP client ada di `/opt/frp/frpc.toml` (running sebagai root).  
Pastikan block berikut sudah ada (sudah ada sejak existing galaxidata):

```toml
[[proxies]]
name = "galaxi-webmail"
type = "tcp"
localIP = "127.0.0.1"
localPort = 8090
remotePort = 8090

[[proxies]]
name = "galaxi-mail-submission"
type = "tcp"
localIP = "127.0.0.1"
localPort = 587
remotePort = 587

[[proxies]]
name = "galaxi-mail-imaps"
type = "tcp"
localIP = "127.0.0.1"
localPort = 993
remotePort = 993
```

> **Catatan:** Ada entry duplicate `galaxi-web-http` di `/opt/frp/frpc.toml`. Perlu dihapus manual agar frpc tidak error saat restart.

---

## Nginx di PUBLIC VPS (172.232.228.53)

Copy `nginx-vps-public.conf` ke `/etc/nginx/sites-available/mail` lalu symlink dan reload:

```bash
sudo ln -s /etc/nginx/sites-available/mail /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

---

## Webmail Client Settings

| Setting       | Value                                   |
|---------------|-----------------------------------------|
| IMAP Server   | `mail.galaxidata.com`                   |
| IMAP Port     | `993`                                   |
| SMTP Server   | `mail.galaxidata.com`                   |
| SMTP Port     | `587`                                   |
| Username      | `user@galaxidata.com` atau `user@daddysgsshop.dpdns.org` |
| Password      | *(sesuai saat dibuat)*                  |

Roundcube URL:
- http://mail.galaxidata.com
- http://mail.daddysgsshop.dpdns.org *(setelah nginx public VPS disetup)*

---

## Troubleshooting

| Masalah | Solusi |
|---------|--------|
| Port 25 timeout ke Gmail/externa | VPS provider memblock outbound port 25. Gunakan relay SMTP atau accept tidak bisa kirim ke provider besar. |
| DKIM invalid | Cek propagation: `dig TXT mail._domainkey.daddysgsshop.dpdns.org @8.8.8.8` |
| Email masuk spam | Pastikan SPF + DKIM + MX valid. Reverse DNS (PTR) juga berpengaruh. |
| Roundcube error login | Cek `docker compose logs mail`, pastikan SSL cert tidak expired. |
| frpc error duplicate name | Hapus salah satu block `galaxi-web-http` yang duplicate di `/opt/frp/frpc.toml` |

---

## Backup Data Mail

```bash
cd /opt/galaxidata/deploy-galaxidata
docker run --rm \
  -v deploy-galaxidata_mail_data:/source \
  -v $(pwd)/backup:/backup alpine \
  tar czf /backup/mail-data-$(date +%F).tar.gz -C /source .
```
