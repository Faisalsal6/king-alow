# REPUBLIK ROLEPLAY — Unified Release Runbook

Dokumen ini menyatukan keamanan akun, audit Pawn, pemeriksaan startup, deployment Br9lo, runtime QA, dan keputusan rilis dalam satu alur. Ikuti urutan tahap; jangan melewati gate hanya karena tahap sebelumnya berhasil.

## Status rilis saat ini

**Status: NOT READY FOR PUBLIC RELEASE.**

GitHub Actions run #306 pada 2026-12-07 berhasil untuk commit `922ef2a039e8f9cf1601782cd2b9aed13b5420af` di branch `rebuild-from-zero`. Job menyelesaikan semua langkah: setup compiler 32-bit, instalasi sampctl yang dipatok, resolusi dependency Pawn, validasi sintaks startup Bash, tes regresi SQLite, kompilasi gamemode, dan upload dua artifact.

Artifact run #306:
- AMX: `republik-roleplay-amx`, artifact ID `16040728411`, SHA-256 archive digest `f58b91b575d0bf3102cee8aa2238959c943bae991cd62fc3a491935c50ad3163`.
- Paket Br9lo: `republik-roleplay-br9lo-package`, artifact ID `16039988861`, SHA-256 archive digest `f8ec13bfd42b3faae77fed3fcd474fbc814037357d5fd82f58c9d844f5bb09ff`.
- Artifact kedaluwarsa pada 2026-12-21.

CI sukses hanya membuktikan langkah otomatis tersebut. CI tidak memasang file ke Br9lo, tidak menjalankan SA-MP live, dan tidak membuktikan server bebas crash.

## Gate 1 — Keamanan akun dan migrasi hash

Tujuan: mempertahankan akun lama tanpa reset password massal.

1. Pertahankan verifier akun lama sebagai skema `legacy_sha256_v1`. Jangan mengubah salt/hash lama sebelum password lama berhasil diverifikasi.
2. Fondasi penanda skema sekarang diterapkan sebagai SQLite schema v2: password_scheme ditambahkan secara aditif dengan default legacy_sha256_v1; migrasi startup memeriksa PRAGMA table_info(accounts) dan idempotent. CI fixture membuktikan salt/hash lama tetap sama. Pada Br9lo, backup database dan verifikasi startup log tetap wajib.
3. Skema baru harus memakai KDF password yang ditinjau (prioritas Argon2id) dan salt unik dari CSPRNG sistem operasi. Simpan versi/parameter KDF agar dapat ditingkatkan.
4. Verifikasi terlebih dahulu library/native yang benar-benar kompatibel dengan Linux dan ABI server Br9lo, termasuk versi, checksum, dependensi, dan perilaku error. Jangan menambahkan plugin/native yang belum dibuktikan dapat dimuat.
5. Login akun lama: verifikasi dengan algoritma lama; jika benar, buat hash baru lalu update hash, salt, dan skema dalam satu transaksi. Jika transaksi gagal, hash lama harus tetap utuh dan akun tidak boleh terkunci permanen.
6. Akun skema baru diverifikasi hanya dengan verifier skema tersebut. Jangan pernah mencatat password atau hash ke log.

Tes wajib:
- Fixture legacy: password benar diterima dan password salah ditolak.
- Hash legacy tetap sama sebelum upgrade.
- Salt CSPRNG berbeda untuk setiap akun; kegagalan CSPRNG/KDF menolak pembuatan akun baru dengan aman.
- Rehash berhasil, login berikutnya memakai skema baru, rollback menjaga hash lama.
- Database campuran legacy/baru lolos reconnect, restart, dan backup/restore.

**Gate:** fondasi skema v2 sudah diterapkan, tetapi keamanan akun belum selesai. Login masih memakai SHA256_PassHash; bcrypt/KDF belum terintegrasi, belum ada rehash, dan kompatibilitas plugin pada Br9lo belum dibuktikan. Ini tetap blocker rilis.

## Gate 2 — Audit seluruh fitur Pawn

Periksa setiap callback dan jalur kegagalan berikut pada source dan tes:
- Lifecycle: connect, disconnect, dialog register/login, spawn, death/respawn, gamemode exit, reconnect, dan slot player reuse.
- Autentikasi: tidak ada command/gameplay sebelum login; state per-player direset saat connect/disconnect; dialog tidak mengautentikasi pemain yang belum valid.
- SQLite: pembukaan database, integrity check, schema lama, query gagal, hasil kosong, result handle dibebaskan, dan database ditutup setelah penyimpanan shutdown.
- Transaksi: registrasi account+bank+needs atomik; deposit/withdraw rollback; autosave; save disconnect/shutdown; batas saldo dan parsing angka.
- HUD/timer: timer hanya dibuat sekali, kegagalan timer membatalkan startup dengan bersih, HUD dibuat/dihapus tepat sekali, tidak ada akses player yang sudah disconnect, dan nilai dibatasi 0–100.
- Input/SQL: validasi nama akun sebelum interpolasi query; validasi panjang dan karakter input; jangan mencatat password.
- Kegagalan: DB tidak siap, query/commit gagal, disk penuh/database terkunci, timer gagal, serta disconnect saat transaksi.

Perubahan Pawn hanya boleh dibuat bila ada defect yang dapat direproduksi atau bukti source yang jelas. Setelah setiap perubahan, jalankan seluruh regression suite dan compile Pawn; jangan menutupi warning/error dengan mengabaikan diagnostik.

## Gate 3 — Startup dan konfigurasi

Sebelum start, pastikan:
- `samp03svr`, `server.cfg`, `br9lo-start.sh`, dan `gamemodes/republik.amx` tersedia.
- `gamemodes/republik.amx` tidak kosong dan berasal dari artifact CI yang sama dengan rilis.
- Br9lo Startup Command: `bash ./br9lo-start.sh`.
- `SERVER_PORT` sama dengan alokasi UDP Br9lo; default repository adalah 7803, tetapi alokasi panel adalah sumber kebenaran.
- `server.cfg` memiliki tepat satu `gamemode0 republik 1`; port/maxplayers sesuai alokasi; tidak ada konfigurasi plugin/filter lama yang tidak dipakai.
- Folder `scriptfiles/` dapat ditulis oleh proses server.
- File executable memiliki izin execute.
- Backup konfigurasi dan database telah diverifikasi.

Wrapper membersihkan entri plugin/filter lama untuk clean build yang menggunakan SQLite bawaan. Jangan menambahkan plugin pihak ketiga tanpa bukti source membutuhkan plugin tersebut dan binary Linux yang cocok sudah diuji.

## Gate 4 — Deployment Br9lo tanpa kehilangan database

1. Hentikan server secara normal.
2. Buat backup terpisah dan verifikasi ukuran/kemampuan baca `scriptfiles/republik.db`. Jangan hapus, kosongkan, atau timpa database pemain.
3. Simpan salinan `server.cfg` dan catat nilai port alokasi panel.
4. Download artifact dari run #306 atau run lebih baru yang seluruh job-nya sukses. Jangan mencampur AMX dari satu run dengan paket/config dari run lain.
5. Upload `gamemodes/republik.amx` ke folder gamemodes dan `br9lo-start.sh` ke root server. Pertahankan database yang ada.
6. Atur Startup Command di panel menjadi `bash ./br9lo-start.sh`.
7. Start server dan simpan log lengkap dari baris pertama. Pastikan log menunjukkan:
   - `[REPUBLIK] Database SQLite siap.`
   - `[REPUBLIK] Auto-save akun aktif setiap 5 menit.`
   - `[REPUBLIK] Gamemode bersih berhasil dimuat.`
8. Jika salah satu marker tidak muncul, hentikan diagnosis dan periksa error awal; jangan menghapus database atau menimpa file pemain untuk mencoba-coba.

Catatan: integrasi GitHub hanya memperbarui repository dan membuat artifact. Ia tidak otomatis mengubah panel Br9lo atau mengunggah file ke host.

## Gate 5 — Runtime, client, persistence, dan crash QA

Lakukan di staging/private instance lebih dahulu. Catat tanggal, versi server, artifact/run ID, port, jumlah pemain, hasil, dan potongan log.

| Area | Uji wajib | Kriteria lulus |
|---|---|---|
| Startup | Start dingin dan restart normal | Gamemode + SQLite siap; tidak ada error fatal |
| Registrasi | Akun baru, nama valid/tidak valid, password batas panjang | Tepat satu akun; data awal benar |
| Login | Password benar/salah, lima kegagalan, cooldown, login sukses | Akses hanya setelah autentikasi; throttle konsisten |
| Reconnect | Putus-sambung berulang dan slot player dipakai ulang | Data dan state pemain tidak tertukar |
| Uang | Balance, deposit, withdraw, angka invalid/overflow | Cash+bank akurat; gagal simpan tidak mengubah saldo |
| Database | Backup, restart, integrity check, tes rollback pada salinan DB | Tidak ada korupsi; transaksi atomik |
| Needs/HUD | Hunger, thirst, stamina, death/respawn, reconnect | Nilai tersimpan; HUD tidak duplikat/flicker |
| Android/PC | Android saja, PC saja, keduanya bersamaan | Dialog, spawn, HUD, command, reconnect bekerja |
| Jaringan | Koneksi dari jaringan eksternal | IP dan UDP port yang dialokasikan benar-benar dapat diakses |
| Beban | Naikkan jumlah pemain bertahap sambil pantau CPU/RAM/log/DB | Tidak ada crash, kebocoran resource, atau error tak terduga |

Simulasi database rusak, disk penuh, dan kegagalan commit hanya pada salinan disposable. Jangan melakukan failure injection terhadap database produksi.

## Gate 6 — Keputusan rilis akhir

Rilis hanya boleh dinyatakan siap jika seluruh syarat berikut benar:
- Semua GitHub Actions terbaru sukses, seluruh regression tests lulus, Pawn compile tanpa diagnostics, dan artifact berasal dari commit yang sama.
- Gate keamanan akun selesai atau ada mitigasi tertulis yang disetujui secara eksplisit; blocker KDF tidak boleh disembunyikan.
- Startup wrapper, AMX, konfigurasi, izin file, dan port hosting diverifikasi.
- Database pemain lama tetap utuh dan backup dapat dipulihkan.
- Tes Android/PC, login, reconnect, transaksi, restart, persistence, external UDP, dan staged load selesai.
- Tidak ada error fatal, crash, data loss, atau konflik konfigurasi yang teramati selama periode uji yang dicatat.

Status akhir harus salah satu dari:
- **PASS — READY FOR RELEASE:** seluruh gate wajib memiliki bukti.
- **BLOCKED:** ada gate wajib yang belum diuji atau belum lulus.
- **FAIL:** ditemukan crash, data loss, error fatal, atau regresi; hentikan rilis dan perbaiki dahulu.

## Bukti yang harus dilampirkan operator Br9lo

Untuk menyelesaikan bagian yang tidak dapat diuji oleh GitHub CI, lampirkan:
1. Log terbaru lengkap `server_log.txt` setelah deployment.
2. Screenshot/teks Startup Command dan alokasi UDP port dari panel (sembunyikan token/credential).
3. Konfirmasi bahwa database lama dipertahankan dan backup dibuat.
4. Hasil koneksi Android dan PC dari jaringan eksternal.
5. Hasil tes reconnect, transaksi, restart, dan jumlah pemain saat load test.

Jangan mengirim API token, password RCON, atau credential hosting ke chat atau repository. Jika credential pernah terpapar, cabut/rotasi melalui panel penyedia.

## Catatan perubahan skema password — 7 Desember 2026

Commit f365f874928da697f1a824d5c3c2184c66e3bf29 telah menambahkan fondasi skema versi 2:
- Kolom password_scheme default legacy_sha256_v1.
- Migrasi startup idempotent dan aditif; salt/hash akun lama tetap utuh.
- Database versi lebih tinggi dari 2 ditolak.
- Workflow #454: 194 regression tests passed, 0 Pawn compiler diagnostics, SFTP upload sukses.

Belum dilakukan: perubahan login ke bcrypt, rehash akun lama, pengujian plugin di Br9lo, dan pembuktian migrasi pada database live. Jangan menganggap gate keamanan selesai.

## Latest startup-diagnostic deployment — workflow #459

The Br9lo startup wrapper now performs a host binary/dependency preflight before executing SA-MP:
- records kernel architecture and `file samp03svr`;
- records `ldd samp03svr` output in `scriptfiles/br9lo-startup-diagnostics.log`;
- refuses to launch when a shared library is reported as missing.

Workflow #459 passed 195 tests, Bash syntax validation, Pawn compilation with 0 diagnostics, and SFTP upload. The remote SFTP listing confirmed the AMX and wrapper were replaced. It did not restart the Br9lo process.

**Next required host action:** start the server from the Br9lo panel using `bash ./br9lo-start.sh`, then inspect `scriptfiles/br9lo-startup-diagnostics.log` and the complete fresh `server_log.txt`. Do not enable bcrypt yet. The KDF integration, live schema verification, login tests, UDP test and load/crash test remain open.


## Br9lo runtime action — access boundary confirmed (workflow #462)

The deployment connection can transfer files by SFTP but cannot execute remote commands. The SSH probe returned `exec request failed on channel 0`. SFTP readback found no `scriptfiles/br9lo-startup-diagnostics.log` yet.

Required panel action:
1. Confirm Startup Command is `bash ./br9lo-start.sh`.
2. Start/restart the server from the Br9lo panel.
3. After the start attempt, run the Pawn build workflow again. The SFTP job now attempts to fetch and print `scriptfiles/br9lo-startup-diagnostics.log` if it exists.
4. Use that file and the complete fresh `server_log.txt` to identify the root cause. Do not claim online status based solely on SFTP success.

No direct server restart, live DB query, or process inspection was possible with the available SFTP-only credentials.
