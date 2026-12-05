# REPUBLIK ROLEPLAY

Starter gamemode GTA San Andreas Multiplayer (SA-MP) berbasis Pawn untuk roleplay Indonesia.

## Fitur yang tersedia
- Registrasi dan login akun per nickname.
- Password disimpan sebagai hash SHA-256 (bukan teks biasa).
- Database SQLite bawaan SA-MP; file republic.db dibuat otomatis.
- Penyimpanan uang tunai, saldo bank, level, pekerjaan, dan fraksi.
- Perintah ekonomi: /bank, /deposit, /withdraw.
- Pekerjaan warga: /kerja dan /ambilgaji.
- Fraksi pengembangan: Polisi, EMS, dan Mekanik melalui /applypolice, /applyems, /applymechanic.
- Status tugas fraksi melalui /duty dan /faction.
- Perintah /houseinfo dan /businessinfo serta tabel database properti sebagai fondasi.

## Perintah pemain
| Perintah | Fungsi |
|---|---|
| /help | Bantuan |
| /stats | Statistik karakter |
| /kerja | Mengambil pekerjaan warga |
| /ambilgaji | Mengambil gaji pekerjaan |
| /bank | Melihat saldo bank |
| /deposit | Menyetor $100 |
| /withdraw | Menarik $100 |
| /applypolice | Bergabung ke fraksi Polisi (mode pengembangan) |
| /applyems | Bergabung ke fraksi EMS (mode pengembangan) |
| /applymechanic | Bergabung ke fraksi Mekanik (mode pengembangan) |
| /duty | Mengubah status tugas fraksi |
| /faction | Melihat fraksi dan status tugas |
| /houseinfo | Informasi sistem rumah |
| /businessinfo | Informasi sistem bisnis |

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
Gamemode membuat republic.db dan tabel accounts, rp_profiles, houses, serta businesses otomatis pada startup pertama. Data fraksi disimpan pada rp_profiles. Jangan hapus file database jika ingin mempertahankan akun. Skema SQL referensi ada di sql/schema.sql.

## Batasan penting versi pengembangan
- Pendaftaran fraksi saat ini langsung memasukkan pemain ke fraksi; belum ada proses seleksi atau persetujuan leader.
- /houseinfo dan /businessinfo masih berupa placeholder. Kepemilikan, pembelian, interior, dan pendapatan properti belum diimplementasikan.
- Kendaraan fraksi, sistem pelayanan EMS, perbaikan mekanik, dan admin command belum diimplementasikan.
- /ambilgaji belum memiliki cooldown atau pemeriksaan aktivitas; jangan buka server publik sebelum menambahkan pembatasan ekonomi.
- Belum dilakukan kompilasi atau uji runtime pada mesin server.

## Jaringan dan keamanan
- Buka/forward UDP port 7777 di firewall dan router.
- Untuk server publik, gunakan VPS dengan IP publik dan uptime memadai.
- Jangan bagikan password RCON.
- Backup republic.db secara berkala; hentikan server sebelum menyalin database.
- Tambahkan rate limit login, logging, validasi ekonomi, persetujuan fraksi, dan sistem admin sebelum membuka server ke publik.
- Compile dan uji pada versi server yang akan dipakai; cek kompatibilitas jika memakai fork open.mp.

## Lisensi
Bebas dimodifikasi untuk proyek REPUBLIK ROLEPLAY.
