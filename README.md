# 🌐 Armbian to DVR Port Forwarding (Orange Pi)

Script otomatis untuk mengarahkan (port forwarding / NAT) lalu lintas jaringan dari board Linux (Orange Pi / Armbian / Debian / Ubuntu) langsung ke IP DVR (CCTV) lokal Anda. 

Sangat berguna jika Anda ingin mengakses DVR dari luar jaringan menggunakan **Tailscale** secara langsung tanpa perlu melakukan konfigurasi proxy di browser atau aplikasi klien.

---

## ✨ Fitur Utama
*   **Simple Input:** Cukup masukkan IP DVR lokal Anda, script akan mengatur semuanya secara otomatis.
*   **TCP & UDP Forwarding:** Meneruskan port-port utama DVR secara bersamaan:
    *   `80` & `8080` & `443` (Web Interface DVR)
    *   `554` (RTSP Video Streaming)
    *   `8000` & `7660` (SDK / Data / Aplikasi HP)
*   **Reboot Persistence:** Menggunakan `iptables-persistent` agar konfigurasi penerusan port otomatis aktif kembali saat Orange Pi dinyalakan ulang.
*   **UFW Firewall Auto-Setup:** Mengonfigurasi kebijakan forwarding UFW secara otomatis (jika UFW terpasang) agar tidak memblokir koneksi.
*   **Clean Uninstaller:** Dilengkapi dengan script `uninstall.sh` untuk menghapus seluruh konfigurasi dan mengembalikan sistem ke kondisi semula.

---

## 🚀 Cara Penggunaan

Buka terminal Orange Pi Anda (sebagai root / menggunakan `sudo`), lalu ikuti langkah di bawah ini:

### 1. Jalankan Setup Port Forwarding
```bash
# Clone repositori ini
git clone https://github.com/Yuu5758/proxy.git
cd proxy

# Jalankan script install
sudo bash install.sh
```
*Script akan meminta Anda memasukkan IP DVR lokal Anda (contoh: `192.168.1.100`).*

### 2. Cara Mengakses DVR Anda
Setelah instalasi selesai, Anda dapat mengakses DVR Anda langsung dengan mengetik IP Tailscale Orange Pi Anda di browser:
`http://<IP-Tailscale-Orange-Pi-Anda>`

---

## 🗑️ Cara Hapus (Uninstall)
Jika Anda ingin menghapus semua aturan port forwarding dan mengembalikan pengaturan jaringan Orange Pi Anda seperti semula, jalankan perintah berikut:

```bash
sudo bash uninstall.sh
```

---

## 📊 Alur Koneksi

```
[Laptop/HP Anda] ──(Koneksi Tailscale)──> [Orange Pi] ──(Port Forwarding/NAT)──> [DVR / CCTV]
```
*(Orange Pi bertindak sebagai gerbang yang meneruskan permintaan koneksi dari HP Anda langsung ke DVR di jaringan lokal).*
