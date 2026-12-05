# REPUBLIK ROLEPLAY

Starter gamemode GTA San Andreas Multiplayer (SA-MP) berbasis Pawn untuk roleplay Indonesia.

## Fitur
- Registrasi dan login akun per nickname.
- Password disimpan sebagai hash SHA-256 (bukan teks biasa).
- Database SQLite bawaan SA-MP; file republic.db dibuat otomatis.
- Penyimpanan uang tunai, saldo bank, level, dan pekerjaan.
- Perintah /help, /stats, /kerja, dan /ambilgaji.
- Spawn awal di area Los Santos.

Ini fondasi awal, belum merupakan server roleplay produksi penuh. Sistem fraksi, kendaraan, rumah, inventory, admin level, anti-cheat, dan ekonomi lanjutan belum dibuat.

## Struktur
- gamemodes/republik.pwn
- server.cfg
- sql/schema.sql

## Kebutuhan
1. Paket dedicated server SA-MP 0.3.7 atau distribusi open.mp yang kompatibel.
2. Pawno compiler dari paket server.
3. Tidak perlu plugin MySQL/streamer untuk versi starter; database menggunakan SQLite native.

## Cara kompilasi dan menjalankan
1. Unduh paket server SA-MP untuk sistem operasi server.
2. Letakkan gamemodes/republik.pwn pada folder gamemodes.
3. Buka dengan Pawno lalu tekan Compile. Pastikan hasilnya gamemodes/republik.amx.
4. Letakkan server.cfg di direktori utama server.
5. Ganti nilai rcon_password dengan password kuat milik sendiri.
6. Jalankan samp-server.exe (Windows) atau ./samp03svr (Linux).
7. Hubungkan klien SA-MP ke IP_SERVER:7777.

## Database
Gamemode membuat republic.db dan tabel accounts otomatis pada startup pertama. Jangan hapus file database jika ingin mempertahankan akun. Skema SQL referensi ada di sql/schema.sql.

## Jaringan dan keamanan
- Buka/forward UDP port 7777 di firewall dan router.
- Untuk server publik, gunakan VPS dengan IP publik dan uptime memadai.
- Jangan bagikan password RCON.
- Backup republic.db secara berkala; hentikan server sebelum menyalin database.
- Tambahkan rate limit login, logging, validasi ekonomi, dan sistem admin sebelum membuka server ke publik.
- Perintah gaji pada starter ini belum memiliki cooldown, jadi perlu diperbaiki sebelum server publik.
- Compile dan uji pada versi server yang akan dipakai; cek kompatibilitas jika memakai fork open.mp.

## Lisensi
Bebas dimodifikasi untuk proyek REPUBLIK ROLEPLAY.
