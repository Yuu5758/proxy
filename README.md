# 🌐 Premium Multi-Port Proxy Server untuk Orange Pi

Script installer otomatis berbasis **Squid Proxy** yang dioptimalkan untuk board Linux seperti Orange Pi (Armbian, Debian, Ubuntu). Script ini mendukung konfigurasi binding IP, pembatasan akses berdasarkan IP client, dan autentikasi username/password.

Proxy ini dikonfigurasi untuk mendengarkan port-port berikut secara bersamaan:
`80`, `443`, `554`, `7660`, `8000`, `8080`

---

## ✨ Fitur Utama

- **Multi-Port Active**: Proxy mendengarkan di port `80`, `443`, `554`, `7660`, `8000`, `8080` secara bersamaan.
- **Bind IP Selector**: Memungkinkan pemilihan IP interface lokal spesifik atau binding ke semua interface (`0.0.0.0`).
- **Access Control List (ACL)**: Whitelist IP tertentu agar hanya perangkat Anda yang dapat menggunakan proxy.
- **Basic Auth (Opsional)**: Pengamanan ekstra menggunakan username dan password.
- **Auto Firewall Configuration**: Otomatis mendeteksi dan mengkonfigurasi aturan port pada `UFW` (Ubuntu Firewall) jika terpasang.
- **Privacy & Anonymity Headers**: Secara otomatis menghapus header `X-Forwarded-For` dan `Via` agar IP asli server/client tetap tersembunyi.

---

## 🚀 Cara Install Langsung Menggunakan GitHub

Anda dapat mengunggah repositori ini ke akun GitHub Anda, lalu jalankan perintah satu baris (one-liner) berikut di terminal Orange Pi Anda.

### 1. Persiapan Repositori GitHub Anda
1. Buat repositori baru di GitHub (misal namanya: `proxy-orangepi`).
2. Masukkan file `install.sh` ke dalam repositori tersebut.
3. Pastikan repositori Anda bersifat **Public**.

### 2. Perintah Instalasi Satu Baris (One-Liner)
Buka terminal Orange Pi Anda (sebagai root/sudo) dan jalankan command berikut:

```bash
curl -sSL https://raw.githubusercontent.com/USERNAME_ANDA/NAMA_REPO/main/install.sh | sudo bash
```

> 💡 **Catatan**: Ganti `USERNAME_ANDA` dengan username GitHub Anda dan `NAMA_REPO` dengan nama repositori GitHub Anda.

---

## 🛠️ Langkah-Langkah Manual (Alternatif)

Jika Anda ingin mendownload dan menjalankannya secara manual di perangkat Orange Pi:

```bash
# Clone repositori
git clone https://github.com/USERNAME_ANDA/NAMA_REPO.git
cd NAMA_REPO

# Berikan izin eksekusi pada script
chmod +x install.sh

# Jalankan script installer
sudo ./install.sh
```

---

## ⚙️ Alur Konfigurasi Saat Instalasi

Saat Anda menjalankan script, Anda akan dipandu melalui beberapa konfigurasi interaktif:

1. **Bind IP Address**: Masukkan IP lokal Orange Pi Anda (misal `192.168.1.100`) jika hanya ingin proxy aktif pada interface tersebut. Tekan **Enter** untuk bind ke semua interface (`0.0.0.0`).
2. **Access Control List**: Batasi akses proxy hanya untuk IP publik client Anda. Jika ingin proxy ini bisa diakses secara publik (terbuka), langsung tekan **Enter**.
3. **Authentication**: Pilih `y` jika ingin mengaktifkan autentikasi username & password, lalu masukkan data credential yang Anda inginkan.

---

## 🧪 Cara Menguji Koneksi Proxy

Setelah instalasi selesai, script akan menampilkan detail akses proxy Anda. Anda bisa mengetesnya menggunakan perintah `curl` dari perangkat client:

### Menggunakan Autentikasi:
```bash
curl -x http://USERNAME:PASSWORD@IP_ORANGE_PI:PORT https://api.ipify.org
```

### Tanpa Autentikasi (Jika dinonaktifkan):
```bash
curl -x http://IP_ORANGE_PI:PORT https://api.ipify.org
```

*(Ganti `IP_ORANGE_PI` dengan IP Orange Pi Anda atau IP Publiknya, dan `PORT` dengan salah satu port yang aktif, misal `8080`)*

---

## 📁 Struktur Konfigurasi yang Dihasilkan
Script akan mencadangkan file asli di `/etc/squid/squid.conf.bak` dan membuat file konfigurasi baru di `/etc/squid/squid.conf` yang bersih, aman, dan siap pakai.

Untuk mengecek log Squid jika terjadi kendala:
```bash
sudo journalctl -u squid -n 50 -f
```
