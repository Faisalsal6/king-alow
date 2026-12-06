# REPUBLIK ROLEPLAY

Gamemode roleplay Indonesia untuk SA-MP 0.3.7 R2, ditulis dengan Pawn dan memakai SQLite bawaan server. Proyek ini sedang dibangun ulang secara bertahap pada branch `rebuild-from-zero`.

> **Status: fondasi awal, belum production-ready.** Source GitHub belum dianggap berhasil diuji di game sampai hasil CI dan tes runtime benar-benar tersedia.

## Fitur yang sudah ada pada milestone fondasi
- Gamemode dasar REPUBLIK ROLEPLAY.
- Registrasi dan login berbasis nickname.
- Password disimpan sebagai hash SHA-256 dengan salt per akun.
- Database SQLite lokal untuk akun, uang tunai, dan rekening bank.
- Sistem bank dasar: `/balance`, `/deposit [jumlah]`, dan `/withdraw [jumlah]`.
- Validasi jumlah transaksi (angka positif, batas saldo, dan pemeriksaan saldo sebelum transaksi).
- Penyimpanan cash dan bank memakai transaksi SQLite (`BEGIN IMMEDIATE`/`COMMIT`/`ROLLBACK`) agar kedua saldo tidak tersimpan setengah saat operasi gagal.
- Penyimpanan saldo saat disconnect dan saat gamemode berhenti normal.
- Auto-save akun online setiap lima menit.
- Saat gamemode dihentikan secara normal, akun pemain yang masih online disimpan sebelum koneksi SQLite ditutup.
- Maksimal lima percobaan login salah.
- Spawn awal dan perintah `/help` serta `/stats`.
- HUD pemain dengan indikator lapar, haus, darah, stamina, cash, dan bank.
- HUD memakai PlayerTextDraw per pemain; bar diperbarui saat nilai berubah, kebutuhan diproses oleh timer 500 ms, dan TextDraw dibersihkan saat disconnect.

## Belum dibuat
- Multi-character dan profil karakter lengkap.
- Persistensi kebutuhan (lapar/haus/stamina) ke SQLite, efek gameplay kebutuhan, inventory, pekerjaan, ekonomi lanjutan, dan rekening bank bersama antar karakter.
- Kendaraan pribadi, rumah, bisnis, fraksi, dispatch.
- Panel admin lengkap, audit log, backup otomatis, dan sistem anti-abuse.
- UI login visual khusus (dialog saat ini masih memakai dialog standar SA-MP).

## Struktur penting
- `gamemodes/republik.pwn` — source gamemode.
- `pawn.json` — entry point, versi compiler, dan dependency include.
- `.github/workflows/pawn-build.yml` — build Pawn otomatis.
- `server.cfg` — contoh konfigurasi server.
- `sql/schema.sql` — skema database milestone awal.
- `BR9LO_DEPLOYMENT.md` — konfigurasi hosting dan prosedur upload untuk milestone SQLite.

## Build

Gunakan sampctl 1.16.0 dan Pawn compiler 3.10.10 yang ditentukan di `pawn.json`:

```bash
sampctl ensure
sampctl build
```

Workflow GitHub Actions mengompilasi source dan mengunggah artifact `republik-roleplay-amx` jika build berhasil. Periksa tab **Actions** untuk hasil compile dan log.

## Instalasi hosting
1. Jalankan build dan pastikan artifact `gamemodes/republik.amx` berhasil dibuat.
2. Upload `gamemodes/republik.amx` ke folder `gamemodes/` di hosting.
3. Gunakan konfigurasi `server.cfg` yang sesuai dengan allocation port hosting. Jangan menyalin port contoh secara membabi buta.
4. Pastikan `gamemodes/republik.amx` ada dan `gamemode0 republik 1` aktif.
5. Pastikan folder `scriptfiles/` dapat ditulis. SQLite akan membuat `scriptfiles/republik.db`.
6. Mulai server dan periksa `server_log.txt` untuk pesan `[REPUBLIK] Database SQLite siap.` dan `[REPUBLIK] Gamemode bersih berhasil dimuat.`
7. Untuk hosting Br9lo, ikuti [panduan deployment](BR9LO_DEPLOYMENT.md). Milestone ini sengaja dijalankan tanpa plugin/filterscript pihak ketiga.

## Catatan keamanan dan kompatibilitas
- Jangan menyimpan password RCON, token Discord, atau kredensial database di GitHub.
- Gunakan port UDP yang dialokasikan hosting; `server.cfg` pada repo hanya contoh.
- Tidak ada plugin pihak ketiga yang diperlukan oleh milestone pertama.
- Pemain Android dan PC dapat memakai server yang sama selama client kompatibel dengan protokol server.
- Jangan membuka server ke publik sebelum uji registrasi, login ulang, salah password, reconnect, disconnect, restart, dan persistensi database.
- Build CI membuktikan compile pada runner CI saja; bukan bukti bebas crash saat runtime atau bebas exploit.

## Proses kualitas

Ikuti [QA_CHECKLIST.md](QA_CHECKLIST.md) untuk pengujian runtime sebelum server dibuka ke publik. Lihat [SECURITY_AUDIT.md](SECURITY_AUDIT.md) untuk batas keamanan dan blocker yang belum boleh dianggap selesai.

Setiap fitur baru harus melewati compile, pemeriksaan perubahan, dan uji kasus yang relevan. Jangan merge ke branch utama jika build gagal atau belum ada hasil pengujian yang diperlukan.

## Migrasi database lama (batas saldo)

Jika server pernah dijalankan dengan database `scriptfiles/republik.db` yang dibuat sebelum batas saldo diterapkan, `CREATE TABLE IF NOT EXISTS` tidak akan mengubah struktur tabel lama. Migrasi ini **harus dijalankan manual saat server dihentikan**:

```bash
python3 tools/migrate_balance_constraints.py scriptfiles/republik.db
```

Di Windows, gunakan:

```powershell
py tools/migrate_balance_constraints.py .\scriptfiles\republik.db
```

Tool akan:
- Memeriksa integritas SQLite, nama tabel, kolom, dan rentang saldo.
- Menolak schema yang tidak dikenal, index/trigger tambahan, atau saldo lama yang di luar batas.
- Membuat backup konsisten bernama `republik.db.pre-balance-migration.bak` sebelum perubahan pertama.
- Membangun ulang tabel dalam satu transaksi dan mempertahankan data akun, hash, salt, saldo, serta tanggal pembuatan.
- Memeriksa integritas database setelah migrasi.

**Jangan jalankan saat server aktif.** Jangan hapus file backup sampai database hasil migrasi diverifikasi. Jika tool menolak migrasi, jangan menghapus atau mengedit database secara manual; simpan database dan backup untuk pemeriksaan.
