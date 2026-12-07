# REPUBLIK ROLEPLAY — Security and runtime audit

This file records known limitations that must be resolved or explicitly accepted before a public release. A successful Pawn compile is not a security certification.

## Current safeguards verified in source

### Account-row invariant during saves

The current `SavePlayerAccount` path begins a SQLite write transaction, checks that the matching account row exists with a `SELECT ... LIMIT 1`, ensures the bank row exists, updates both balances, and commits only if every operation succeeds. On a failed query it rolls back. This addresses the previously identified missing-account-row gap without relying on an unverified affected-row native.

This is a source-level safeguard, not proof that every SQLite native behaves correctly under the actual Br9lo runtime. Transaction behavior still requires live-server testing.

## Confirmed current limitations

### Password salt entropy and password KDF

The current gamemode derives a per-account salt from `GetTickCount()`, Pawn `random()` outputs, and `playerid`, then hashes that seed with the fixed string `REPUBLIK-ACCOUNT-SALT`. These are not cryptographically secure entropy sources. The account password is processed with `SHA256_PassHash`, but this is not a modern, configurable password KDF with a tunable work factor.

**Release blocker:** replace salt generation and password storage with a reviewed cryptographic design backed by a trusted secure-random source and a password KDF available in the actual hosting environment. Do not add an unverified native/plugin dependency just to make this appear fixed. Existing account hashes require a planned versioned migration and password rehash flow. Do not silently invalidate existing player accounts.

### Runtime behavior not covered by CI

The CI pipeline runs Python SQLite regression tests and compiles the Pawn gamemode. It does not execute the gamemode under a live SA-MP server. The following still require host testing:
- SQLite native behavior and transaction rollback inside SA-MP.
- Dialog registration/login flow, reconnects, and duplicate account edge cases.
- Deposit/withdraw rollback behavior under real database errors.
- Save-on-disconnect, save-on-shutdown, and abrupt process termination.
- Multiple concurrent players and repeated transactions.
- Android and PC client compatibility.
- Hosting restart, file permissions, database lock and disk-full behavior.
- Whether the Br9lo panel's allocated UDP port and uploaded AMX match the configuration.

### Existing database schema compatibility

The gamemode uses `CREATE TABLE IF NOT EXISTS`; this does not retrofit balance CHECK constraints into tables created by older versions. Run `tools/migrate_balance_constraints.py` only with the SA-MP server stopped and only after a verified backup. The migration tool deliberately refuses unknown schema layouts or invalid balances.

## Release gate

Do not describe the server as crash-free or production-ready until the password-storage blocker is resolved or explicitly mitigated, the database migration status is verified, and the runtime checklist is completed with actual server logs. Preserve a backup before any live database migration. Never run the offline migration tool while the SA-MP server is using the database.


## Player-needs persistence

The `player_needs` table is created additively at gamemode startup with range checks for hunger, thirst, and stamina (0..100). Existing accounts receive a default row on first connect if one is absent. Needs are loaded before the login dialog is shown and are saved in the same SQLite transaction as cash and bank. The schema addition does not rebuild or rewrite existing account/bank tables.

Remaining runtime risks: verify that the Br9lo SQLite native supports the exact multi-column query path, that legacy account loading behaves correctly, and that transaction rollback works under an induced failure on a disposable database. This source change is not evidence of runtime success.


### Login throttling scope

The source now stores failed-login counters in SQLite using the composite account-name and client-IP key. Five failures within a five-minute window trigger a 60-second cooldown for that account/IP pair; the cooldown survives reconnects and is cleared after successful login. The original five-attempt per-connection kick remains as an additional guard. A different IP does not inherit the same cooldown, avoiding a global account lockout by an unrelated remote client.

This is not yet live-runtime verified. Shared household/mobile-carrier NAT means players using the same public IP can share the cooldown. The implementation also depends on the host SQLite build supporting the date/time expressions used by the queries. Confirm these behaviors on Br9lo before public release; do not treat source tests as proof of live anti-abuse effectiveness.

### Public endpoint is configuration, not reachability proof

The repository documents `45.154.98.154:7803` and configures the server port as `7803`. This only records the intended endpoint. It does not prove that Br9lo has allocated UDP port 7803, that the process is listening, or that packets reach the server from an external network. Verify the allocation and perform a real external-client connection test before advertising the address.


## Latest automated verification (2026-12-07)

GitHub Actions push run #254 completed successfully for branch `rebuild-from-zero`, commit `4e90e2e4d4414ff2c3deb9640f990fbad0559b6b`:
- All 40 Python SQLite regression tests passed (`Ran 40 tests`, `OK`).
- Pawn compiler 3.10.10 completed with zero compiler diagnostics; the workflow's compile step succeeded.
- The build verified `gamemodes/republik.amx` and uploaded the `republik-roleplay-amx` artifact (artifact ID `16009641470`; ZIP SHA-256 `7e377813ddf3d94490a1cc4e3e87aa04f3bcb4ccccc6f8464244abd23f838e2d`).
- The latest tests include persistence of cash, bank, and needs after closing/reopening SQLite, and atomic rollback when a needs write fails.
- The owner separately reported successful spawn, registration, and login on Android and PC in the project conversation; this is operator-reported testing, not CI evidence.

Build evidence: https://github.com/Faisalsal6/king-alow/actions/runs/47701735832

This evidence verifies the tested source-level checks and build only. It does not resolve the password salt/KDF release blocker, prove resistance to runtime crashes, or replace Br9lo persistence, load, reconnect, database-failure, and shutdown tests. The artifact is a compiled AMX, not proof that it has been deployed or tested on the hosting panel.

## Reconnect-resistant login throttling (source update)

The gamemode now stores failed-login counters in SQLite using the composite account-name and client-IP key. Five failures within a five-minute window trigger a 60-second cooldown for that account/IP pair. The cooldown survives disconnect/reconnect and is cleared after a successful login. A different IP does not inherit the same lockout, reducing the risk that an unrelated remote client can lock out the account globally.

This is a defense-in-depth control, not a substitute for stronger password hashing or a cryptographically secure salt. The IP is supplied by the SA-MP connection and may represent a shared mobile-carrier or household NAT; players behind the same public IP can therefore share the cooldown. Live Br9lo testing is required to confirm the SQLite date functions, IP native behavior, and reconnect flow in the actual server runtime.


## Rencana migrasi password kompatibel (belum diterapkan)

Tujuan: mempertahankan seluruh akun lama dan menaikkan keamanan hash tanpa reset password massal.

### Format versi yang dituju

- Akun lama tetap dikenali sebagai `legacy_sha256_v1`; pasangan `salt` dan `passhash` lama tidak diubah sebelum password lama berhasil diverifikasi.
- Tambahkan penanda versi algoritma secara aditif (misalnya kolom `password_scheme` dengan default `legacy_sha256_v1`). Migrasi schema wajib diuji terhadap salinan database lama terlebih dahulu.
- Format baru menggunakan KDF password yang ditinjau (prioritas Argon2id; alternatif hanya jika library tepercaya dan kompatibel dengan Linux Br9lo tersedia), salt acak unik dari CSPRNG sistem operasi, serta parameter KDF yang disimpan/ditandai agar dapat dinaikkan di masa depan.
- Implementasi harus menggunakan library/native plugin yang sumber, versi, checksum, ABI Linux 32-bit/64-bit, dependensi, dan perilaku error-nya sudah diverifikasi. Jangan menganggap plugin tersedia hanya karena nama atau contoh kode ditemukan.

### Alur login dan rehash

1. Baca skema hash akun. Untuk `legacy_sha256_v1`, hitung hash dengan prosedur lama yang sama persis dan bandingkan dengan hash tersimpan.
2. Jika password salah, jalankan throttling yang sudah ada; jangan mengubah hash.
3. Jika password benar, buat salt CSPRNG baru, hitung KDF baru, lalu perbarui hash + salt + skema dalam satu transaksi SQLite.
4. Jika update rehash gagal, jangan menghapus atau menimpa hash lama. Catat kegagalan tanpa mencatat password/hash; kebijakan akses harus diputuskan eksplisit dan diuji agar kegagalan upgrade tidak menyebabkan kehilangan akun.
5. Akun dengan skema baru diverifikasi hanya memakai verifier skema tersebut. Rehash ulang bila parameter KDF sudah usang.
6. Jangan pernah menyimpan password asli, mengirimkannya ke log, atau meminta pemain mengubah password hanya karena migrasi.

### Syarat sebelum implementasi

- [ ] Pilih dan audit implementasi KDF + CSPRNG yang benar-benar dapat dijalankan pada image Br9lo.
- [ ] Buktikan compile Pawn dan pemuatan native pada server SA-MP target.
- [ ] Uji fixture hash lama: password benar diterima, password salah ditolak, hash lama tetap valid sebelum upgrade.
- [ ] Uji rehash sukses dan verifikasi login berikutnya menggunakan skema baru.
- [ ] Uji rollback saat penulisan hash baru gagal; hash lama harus tetap utuh.
- [ ] Uji database lama dengan akun campuran (belum upgrade dan sudah upgrade), reconnect, restart, dan backup/restore.
- [ ] Uji batas panjang password, salt acak berbeda untuk setiap akun, serta kegagalan CSPRNG/KDF (fail closed untuk pembuatan hash baru).
- [ ] Jalankan seluruh tes regresi dan compile tanpa diagnostics; lakukan uji runtime di server staging sebelum produksi.

**Status:** desain kompatibilitas terdokumentasi; migrasi kode belum diterapkan. Repositori saat ini hanya memuat dependency standar SA-MP dan belum membuktikan adanya KDF modern/CSPRNG yang aman pada Br9lo. Karena itu menambahkan pemanggilan plugin/native yang belum diverifikasi akan menambah risiko crash dan mengunci pemain dari akun lama. Jangan tandai blocker keamanan selesai sampai seluruh syarat di atas lolos.

## CI terbaru

GitHub Actions run #306 (run ID `47776949494`) selesai dengan status sukses pada commit dokumentasi QA yang diperiksa. Semua langkah job dilaporkan selesai, termasuk 47 tes regresi SQLite, validasi sintaks startup Bash, kompilasi Pawn, dan unggah artifact AMX serta paket Br9lo. Ini tetap bukti CI, bukan bukti instalasi atau runtime Br9lo.
