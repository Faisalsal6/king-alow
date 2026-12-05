# REPUBLIK ROLEPLAY

Gamemode dasar GTA San Andreas Multiplayer (SA-MP) berbasis Pawn untuk server roleplay Indonesia.

## Fitur yang sudah dibuat di source
- Registrasi/login per nickname; password disimpan dengan SHA-256 PassHash.
- Database SQLite lokal: akun, profil, fraksi, hukuman, aset, rumah, dan bisnis.
- Ekonomi dasar: uang tunai, rekening bank, deposit, withdraw, pekerjaan dan gaji dengan cooldown sesi 5 menit.
- Fraksi Polisi, EMS, dan Mekanik; status duty.
- Polisi duty: /arrest dan /release; masa tahanan berkurang otomatis per menit.
- EMS duty: /heal pemain dalam jarak 5 meter.
- Mekanik duty: /repair kendaraan yang sedang dikendarai.
- Properti: daftar dan pembelian/penjualan rumah; pembelian bisnis dan pengambilan pendapatan.
- Kendaraan pribadi model Infernus: beli, panggil, dan simpan sementara.
- Perintah admin RCON: /setcash, /setfaction, /kick.
- Data akun dan kepemilikan aset disimpan ke SQLite.

## Perintah pemain
| Perintah | Fungsi |
|---|---|
| /help | Daftar perintah |
| /stats | Statistik dan sisa hukuman |
| /kerja, /ambilgaji | Pekerjaan dan gaji (cooldown 5 menit) |
| /bank, /deposit, /withdraw | Mengelola uang bank |
| /applypolice, /applyems, /applymechanic | Bergabung ke fraksi |
| /duty, /faction | Status fraksi |
| /houseinfo, /buyhouse ID, /sellhouse | Rumah |
| /businessinfo, /buybiz ID, /collectbiz | Bisnis |
| /buycar, /mycar, /parkcar | Kendaraan pribadi |
| /arrest ID MENIT, /release ID | Polisi duty |
| /heal ID | EMS duty |
| /repair | Mekanik duty, saat berada di kendaraan |

Perintah admin memerlukan login RCON in-game terlebih dahulu:
- /setcash ID JUMLAH
- /setfaction ID 0-3
- /kick ID

## Struktur repository
- `gamemodes/republik.pwn` — source gamemode.
- `server.cfg` — konfigurasi server.
- `sql/schema.sql` — referensi struktur tabel.
- `README.md` — panduan ini.

## Cara memasang
1. Unduh paket server SA-MP 0.3.7 atau open.mp yang kompatibel.
2. Salin `gamemodes/republik.pwn` ke folder `gamemodes`.
3. Buka file dengan Pawno dan compile menjadi `gamemodes/republik.amx`.
4. Salin `server.cfg` ke folder utama server.
5. Ubah `rcon_password` menjadi password kuat dan unik.
6. Jalankan server (`samp-server.exe` di Windows atau binary server di Linux).
7. Buka UDP port 7777 dan sambungkan klien ke IP server:7777.

## Dependensi dan kompatibilitas
- Menggunakan SQLite native dan fungsi SA-MP.
- Source ini tidak membutuhkan plugin MySQL, sscanf, atau streamer.
- SHA256_PassHash harus tersedia pada server/include yang digunakan. Pastikan include `a_samp.inc` berasal dari distribusi yang mendukung native tersebut.
- Compile menggunakan versi server yang sama dengan runtime. Periksa semua warning/error compiler sebelum menjalankan.

## Catatan penting sebelum dibuka untuk publik
Ini adalah **rilis pengembangan / fondasi gamemode**, bukan server publik siap produksi. Belum ada hasil compile dan uji runtime yang dapat diklaim dari repository ini. Lakukan pengujian pada server lokal terlebih dahulu.

Batasan yang masih perlu dikerjakan:
- Pendaftaran fraksi masih self-service; perlu persetujuan leader dan sistem rank.
- Rumah/bisnis masih berupa katalog ID dan kepemilikan dasar; belum ada checkpoint/interior, lokasi transaksi, pajak, atau sistem bisnis penuh.
- Kendaraan pribadi saat ini hanya model tetap dan spawn sementara; belum ada garasi berbasis lokasi, kunci, bensin, damage persistence, atau posisi parkir persisten.
- Sistem penahanan masih sederhana; perlu validasi roleplay, bukti, log, dan perlindungan penyalahgunaan.
- Admin memakai autentikasi RCON; belum ada level admin berbasis akun, log admin, ban, mute, atau sistem laporan.
- Belum ada sistem karakter multi-slot, inventory, item, pekerjaan kompleks, faction HQ, dispatch, phone, inventory, anti-cheat, backup otomatis, maupun panel web.
- Perlu rate-limit login, logging, pemeriksaan transaksi atomik, validasi jarak/roleplay, dan audit keamanan sebelum server publik.

## Keamanan operasional
- Jangan pernah membagikan password RCON.
- Ganti password RCON bawaan sebelum server online.
- Backup `republic.db` secara berkala dan hentikan server sebelum menyalin database.
- Jangan mengunggah database akun pemain ke repositori publik.
- Gunakan VPS yang dikelola dengan firewall dan pembaruan keamanan.

## Lisensi
Bebas dimodifikasi untuk proyek REPUBLIK ROLEPLAY.
