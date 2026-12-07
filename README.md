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
- Hunger, thirst, dan stamina disimpan pada tabel SQLite `player_needs`; data dimuat saat pemain tersambung, akun lama mendapat nilai awal 100/100/100, dan penyimpanan kebutuhan berada dalam transaksi yang sama dengan cash/bank.

- Laporan bantuan pemain: `/report [pesan]`; admin yang login RCON dapat melihat lima laporan terbuka terbaru dengan `/reports` dan menutupnya dengan `/reportclose [ID]`. Laporan tersimpan di SQLite dan dibatasi satu laporan per pemain setiap 60 detik.\n\n- Transfer item antar pemain: `/giveitem [playerid] [itemid] [jumlah]` untuk roti, air mineral, dan medkit. Penerima harus online, terautentikasi, berada dalam jarak 3 meter serta interior/dunia yang sama; transaksi SQLite atomik, batas stack 100, cooldown 3 detik.

## Belum dibuat
- Multi-character dan profil karakter lengkap.
- Efek gameplay kebutuhan (misalnya konsekuensi lapar/haus), inventory, pekerjaan, ekonomi lanjutan, dan rekening bank bersama antar karakter.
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

## Alamat server

Alamat koneksi REPUBLIK ROLEPLAY: **`45.154.98.154:7803`** (SA-MP UDP). Pastikan port pada konfigurasi hosting adalah `7803` dan sesuai dengan alokasi UDP Br9lo.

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


## Persistensi kebutuhan karakter

Versi ini menambahkan tabel `player_needs` secara aditif. Server membuat tabel jika belum ada; akun lama yang belum memiliki baris kebutuhan dibuat dengan nilai default 100 untuk lapar, haus, dan stamina. Nilai yang tersimpan dimuat saat pemain connect dan diperbarui dalam transaksi penyimpanan akun (cash, bank, dan kebutuhan). Skema referensi ada di `sql/schema.sql`.

Pembaruan ini tidak memerlukan migrasi offline khusus dan tidak mengubah tabel akun/bank lama. Tetap hentikan server dan buat salinan `scriptfiles/republik.db` sebelum mengganti AMX. Jika query pembuatan atau pemuatan kebutuhan gagal, pemain ditolak masuk agar data tidak dimainkan dengan status yang belum berhasil dimuat.


## Sistem bisnis pemain (CI rollout)
- `/business` menampilkan tiga lokasi bisnis awal beserta harga, pemilik, dan kas.
- `/buybiz [ID]` membeli bisnis hanya dari jarak 5 meter di dunia/interior utama; satu akun maksimal satu bisnis.
- `/bizdeposit [jumlah]` dan `/bizwithdraw [jumlah]` memindahkan uang tunai dan kas bisnis dalam transaksi SQLite atomik.
- Tabel `businesses` dan `business_transactions` dibuat secara additive; lokasi awal dimasukkan dengan `INSERT OR IGNORE` sehingga pemilik/kas yang sudah tersimpan tidak ditimpa saat restart.
- Batas saldo tunai/kas bisnis adalah $2.000.000.000. Sistem pemasukan pelanggan, stok, pekerja, dan penjualan bisnis belum termasuk milestone ini.


### Toko bisnis, stok, dan penjualan pemain
- `/shop [ID bisnis]` menampilkan katalog dan stok untuk tiga lokasi bisnis.
- `/buyitem [ID item] [jumlah]` hanya berfungsi ketika pemain berada maksimal 5 meter dari lokasi toko di interior/virtual world utama.
- Item: Roti ($50), Air Mineral ($30), Medkit ($250); jumlah pembelian 1–100 dan kapasitas stack inventaris tetap maksimal 100.
- Pembelian memotong saldo, menambah inventaris, mengurangi stok, menambah kas bisnis, dan menulis ledger `sale` dalam satu transaksi SQLite.
- Stok awal dimasukkan dengan `INSERT OR IGNORE`; restart tidak mengisi ulang stok yang telah terjual.


### Job progression (added)
Job assignments and cooldowns remain in `player_jobs`. Additive `player_job_progress` stores XP, level (1–20), completed jobs, and lifetime job earnings. A completed, audited payout grants 25 XP; each level requires progressively 100 × current level XP, and job pay gains 2% per level above level 1. Existing player/job records are preserved.


### Factions and organizations
- Four seeded organizations: police, medical, city government, and official mechanics.
- `/factions` lists organizations; `/faction` displays the player's current membership and rank.
- RCON administrators assign/remove membership with `/setfaction [playerid] [factionid 0-4] [rank 0-10]`; faction ID 0 and rank 0 remove membership.
- Membership persists by account. Every change is recorded in `faction_audit` within the same SQLite transaction.
