# REPUBLIK ROLEPLAY

Gamemode roleplay Indonesia untuk GTA San Andreas Multiplayer (SA-MP) / runtime yang kompatibel, ditulis dengan Pawn dan menggunakan SQLite lokal.

> **Status proyek: pengembangan aktif.** Source menyediakan banyak sistem inti roleplay, tetapi commit terbaru tetap harus di-compile dengan compiler server yang dipakai dan diuji di server lokal sebelum dipasang ke server publik. Keberhasilan commit GitHub atau pemeriksaan struktur source bukan bukti bahwa server sudah lolos uji runtime.

## Fitur pada source

### Akun, karakter, dan penyimpanan
- Registrasi dan login berdasarkan nickname.
- Password menggunakan native `SHA256_PassHash`; pastikan include dan runtime yang dipakai mendukung native tersebut.
- Data karakter dasar: nama, umur, gender, dan skin.
- SQLite lokal untuk akun, profil, karakter, kebutuhan, inventory, aset, kendaraan, properti, aktivitas admin, dan laporan darurat.
- Penyimpanan kebutuhan lapar, haus, stamina, uang, dan data aset.
- Validasi nickname untuk karakter yang hanya memakai huruf, angka, dan underscore.

### HUD, kebutuhan, dan inventory
- HUD uang serta status kebutuhan.
- Tata letak HUD terpisah untuk Android landscape dan PC widescreen: `/hud android` dan `/hud pc`; `/hud on/off/status` tetap tersedia.
- Android: panel identitas ringkas di kiri-atas setelah area radar, sedangkan Vital Status ditempatkan di sisi kanan pada area bawah-tengah (sekitar koordinat kanvas 640x448: x=400-635, y=264-339) agar tidak memakai sudut kanan-bawah untuk tombol aksi.
- PC: Vital Status tetap di kanan-bawah; radar GTA bawaan dibiarkan di kiri-bawah. Radar dan ikon kontrol sentuh adalah UI klien, bukan PlayerTextDraw yang dapat dipindahkan oleh Pawn.
- Bar kebutuhan memakai satu kolom label, bar, dan persentase; notifikasi tetap berada di jalur terpisah. Layout dipilih manual karena Pawn tidak memperoleh orientasi/resolusi klien secara langsung.
- Uji HUD memeriksa koordinat panel, batas kanvas, kolom bar, dan reservasi area kontrol Android. Pengujian source tidak menggantikan inspeksi visual pada perangkat fisik.
- Kebutuhan lapar, haus, dan stamina dengan pembaruan berkala.
- Inventory: tekan **N** atau gunakan `/inv`.
- Item: `/buyitem ID JUMLAH`, `/useitem ID`.
- ID item: `1 = roti`, `2 = air mineral`, `3 = kotak P3K`.
- Bagasi kendaraan: `/trunk`, `/putitem ID JUMLAH`, `/takeitem ID JUMLAH`.
- Perpindahan item antara inventory dan bagasi melakukan validasi kapasitas serta penyimpanan.

### Pekerjaan dan ekonomi
- Tiga rute pekerjaan: kurir, supir bus, dan pekerja umum.
- Setiap rute memiliki empat checkpoint serta upah dan bonus penyelesaian.
- `/kerja`, `/ambilgaji`, dan `/batalkerja`.
- Bank: `/bank`, `/deposit`, dan `/withdraw`.
- Transfer uang tunai ke pemain terdekat: `/pay ID JUMLAH`.
- Pembelian makanan/minuman: `/makan` dan `/minum`.
- Transaksi penting memeriksa hasil penyimpanan dan melakukan pemulihan data jika penulisan database gagal. Pemulihan berantai ini bukan transaksi SQLite atomik; backup dan pengujian tetap wajib.

### Fraksi dan layanan darurat
- Fraksi Polisi, EMS, dan Mekanik.
- Pengajuan fraksi dan panel persetujuan admin.
- Status bertugas/duty, radio fraksi, dan daftar anggota.
- Polisi bertugas: `/arrest ID MENIT` dan `/release ID`.
- EMS bertugas: `/heal ID` dengan validasi jarak.
- Mekanik bertugas: `/repair` dan riwayat servis kendaraan.
- Panggilan darurat: `/911 DESKRIPSI` untuk Polisi dan `/112 DESKRIPSI` untuk EMS.
- Dispatch: `/calls`, `/respond NOMOR_TIKET`, `/closecall NOMOR_TIKET`, `/callinfo NOMOR_TIKET`, `/callstatus`, `/callhistory`, `/callgps`, `/stopcallgps`, `/dispatchhistory`, dan `/dispatchstats`.
- Tiket darurat disimpan di SQLite. Penugasan petugas aktif dilepas saat server restart agar petugas dapat mengambil alih kembali.

### Rumah dan bisnis
- Tiga rumah katalog dengan interior, sistem kunci, dan akses kunci tamu.
- Rumah: `/houseinfo`, `/buyhouse ID`, `/sellhouse`, `/enter`, `/exit`, `/lockhouse`, `/givehousekey ID`, dan `/removehousekey ID`.
- Dua bisnis katalog.
- Bisnis: `/businessinfo`, `/buybiz ID`, `/sellbiz`, dan `/collectbiz`.
- Penjualan rumah/bisnis memberikan pengembalian 50% sesuai katalog. Pendapatan bisnis memiliki cooldown satu jam.
- Transaksi properti memvalidasi pemilik, saldo, serta hasil query dan penyimpanan.

### Kendaraan dan SIM
- Dealer dengan delapan pilihan kendaraan: Infernus, Sultan, Banshee, Elegy, Sentinel, Premier, Cheetah, dan Jester.
- Kendaraan pribadi: `/dealer`, `/buycar`, `/mycar`, `/parkcar`, dan `/sellcar`.
- Kontrol kendaraan: `/engine`, `/vlock`, `/fuel`, `/refuel LITER`, dan `/carcolor WARNA1 WARNA2`.
- Bahan bakar, kondisi kendaraan, warna, dan lokasi parkir tersimpan ke SQLite.
- Bagasi kendaraan terhubung dengan inventory.
- Ujian SIM mobil: `/sim` dan `/simtest`.

### Administrasi
- Panel OWNER dan level admin berbasis database.
- Perintah administrasi meliputi pengelolaan pemain, ekonomi, fraksi, pengumuman, waktu/cuaca, dan audit sesuai level akses.
- RCON tetap merupakan kredensial server terpisah; jangan membagikan password RCON.

## Perintah utama

| Area | Perintah |
|---|---|
| Umum | `/help`, `/tutorial`, `/stats`, `/spawn` |
| Inventory | `/inv`, `/buyitem`, `/useitem`, `/trunk`, `/putitem`, `/takeitem` |
| Ekonomi | `/bank`, `/deposit`, `/withdraw`, `/pay`, `/makan`, `/minum` |
| Pekerjaan | `/kerja`, `/ambilgaji`, `/batalkerja` |
| Fraksi | `/applypolice`, `/applyems`, `/applymechanic`, `/duty`, `/faction`, `/factionmembers` |
| Rumah | `/houseinfo`, `/buyhouse`, `/sellhouse`, `/enter`, `/exit`, `/lockhouse` |
| Bisnis | `/businessinfo`, `/buybiz`, `/sellbiz`, `/collectbiz` |
| Kendaraan | `/dealer`, `/buycar`, `/mycar`, `/parkcar`, `/sellcar`, `/engine`, `/vlock`, `/fuel`, `/refuel`, `/carcolor` |
| Darurat | `/911`, `/112`, `/calls`, `/respond`, `/closecall`, `/callstatus`, `/callhistory` |
| SIM | `/sim`, `/simtest` |

Gunakan `/help` di dalam game untuk melihat panduan perintah yang ditampilkan gamemode. Untuk menyesuaikan HUD dengan perangkat, gunakan `/hud android` pada SA-MP Android atau `/hud pc` pada PC. Pilihan layout berlaku untuk sesi pemain; HUD dapat disembunyikan/ditampilkan dengan `/hud off` dan `/hud on`. Beberapa perintah memiliki syarat login, jarak, status duty, kepemilikan aset, atau level admin.

## Struktur repository

- `gamemodes/republik.pwn` — source utama gamemode.
- `server.cfg` — konfigurasi server contoh untuk nama mode, port, player limit, dan RCON.
- `sql/schema.sql` — referensi skema SQLite lengkap yang digunakan source.
- `docs/gps-audit-las-venturas.md` — inventaris koordinat dan batasan GPS fasilitas Las Venturas.
- `docs/gps-inventory-san-andreas.md` — ringkasan cakupan alias GPS dan fasilitas yang belum memiliki titik terverifikasi.
- `tests/test_login_spawn_flow.py` — tes regresi statis alur login/spawn.
- `tests/test_gps_directory.py` — tes direktori GPS, batas koordinat, pemisahan ikon kota/dispatch, dan area aman HUD.
- `tests/test_responsive_hud.py` — tes regresi pilihan layout Android/PC dan visibilitas elemen HUD.
- `README.md` — dokumentasi proyek.
- Compiler Pawno, folder include, binary server, dan runtime **tidak disertakan** dalam repository ini; gunakan paket server yang kompatibel.

## Instalasi dan compile

1. Siapkan paket server SA-MP 0.3.7 atau runtime kompatibel yang akan dipakai. Jangan mencampur include dari satu versi dengan binary server versi lain.
2. Salin `gamemodes/republik.pwn` ke folder `gamemodes` pada paket server.
3. Gunakan compiler Pawno/Pawn dari paket yang sama. Dari folder `pawno`, compile dengan:

   ```powershell
   .\pawncc.exe "..\gamemodes\republik.pwn" -i"include" -o"..\gamemodes\republik.amx"
   ```

4. Pastikan `gamemodes/republik.amx` berhasil dibuat dan hasil compiler menunjukkan **0 error**. Target kualitas source adalah **0 warning**.
5. Salin `server.cfg` ke folder utama server. Ganti nilai `rcon_password` dari placeholder menjadi password kuat dan unik sebelum menjalankan server.
6. Pastikan folder `scriptfiles` ada dan dapat ditulis oleh proses server. Database dibuat/diakses sebagai `scriptfiles/republic.db` pada runtime SA-MP standar.
7. Jalankan server dan periksa log startup. Gamemode harus menampilkan pesan database berhasil dimuat tanpa error SQLite.
8. Uji akun baru, login ulang, transaksi ekonomi, inventory, pekerjaan, properti, kendaraan, dispatch, restart server, dan reconnect sebelum server dibuka untuk publik.

### GPS dan direktori lokasi kota

- Direktori layanan utama mencakup alias rumah sakit, kepolisian, pemadam, balai kota yang memang ada pada peta, serta lokasi publik transportasi di tiga kota dan wilayah pedesaan.

- GPS kota mendukung pusat distrik, fasilitas kesehatan, kepolisian, pemadam, gedung pemerintahan, pengadilan, bandara/terminal penerbangan, stasiun, halte bus, kotak pos, rumah, bisnis, dan checkpoint pekerjaan.
- `/gps off` menghapus tujuan kota dan, bila shift masih aktif, memulihkan ikon 51 ke checkpoint kerja terbaru; ikon laporan darurat (ID 50) tidak disentuh.
- Titik bangunan, ramp akses, dan pusat distrik diberi label berbeda. Koordinat yang tidak masuk batas dunia ditolak sebelum ikon dipasang.
- Panel kebutuhan dan bantuan cepat ditempatkan di dalam kanvas virtual 640×448 agar tidak melewati batas render standar pada HP maupun PC.
- Alias bank yang memiliki titik GPS: `/gps banklv`, `/gps bankfortcarson`, `/gps banklasbarrancas`, dan `/gps bankpalomino`; tiga titik pedesaan memakai referensi waypoint komunitas dan tetap perlu uji runtime.
- Las Venturas memiliki dua alias pengadilan: `/gps courtlv` dan `/gps courtcomelot`. Peta dasar tidak memiliki City Hall atau gedung kantor pos/terminal bus antarkota LV; jangan menukar fungsi City Planning Department, kotak pos, atau terminal bandara.
- Lihat [inventaris GPS San Andreas](docs/gps-inventory-san-andreas.md), [katalog lengkap 211 alias GPS](docs/gps-command-catalog.md), [audit GPS Las Venturas](docs/gps-audit-las-venturas.md), dan tes [direktori GPS](tests/test_gps_directory.py). Validasi statis tidak menggantikan uji lokasi pada client/server.

## Build otomatis GitHub Actions

Repository menyediakan workflow `.github/workflows/pawn-build.yml` dan konfigurasi `pawn.json`.

- Build berjalan otomatis setiap ada push ke `main` atau pull request yang menargetkan `main`.
- Workflow memasang `sampctl` versi 1.16.0, memakai include SA-MP `0.3.7-R2-2-1`, menjalankan tes regresi login, spawn, GPS, dan HUD, lalu menjalankan `sampctl build`.
- Buka tab **Actions** di GitHub dan pilih **Pawn build** untuk melihat hasil serta log compile.
- Jika build berhasil, artifact bernama `republik-roleplay-amx` berisi `gamemodes/republik.amx` tersedia untuk diunduh selama 14 hari.
- Build CI hanya membuktikan source dapat dikompilasi pada lingkungan tersebut. CI tidak menjalankan server SA-MP secara penuh dan tidak menggantikan pengujian lokal dengan paket server yang benar-benar akan dipakai.

## Update otomatis versi lengkap ke Br9lo

Untuk menerbitkan satu versi fitur yang sudah lengkap, buat GitHub Release bertag semantik seperti `v1.2.3` dan arahkan ke commit pada branch `main`. Menerbitkan release memicu workflow Pawn build secara otomatis.

- Workflow memvalidasi format tag dan memastikan tag menunjuk ke commit terbaru di `main`.
- Workflow menjalankan regresi login/spawn, compile seluruh gamemode menjadi `gamemodes/republik.amx`, lalu mengunggah hasil build ke `/gamemodes/republik.amx` di Br9lo setelah verifikasi ukuran file.
- Restart graceful hanya diminta jika query SA-MP mengonfirmasi nama server REPUBLIK ROLEPLAY dan jumlah pemain **0**. Jika pemain masih online, mereka tidak diputus; file AMX sudah diperbarui dan akan dipakai saat server mengalami restart normal berikutnya.
- Push biasa ke `main` tetap hanya build dan membuat artifact; itu tidak menerbitkan atau memasang versi ke server.
- Untuk deployment terkontrol dari `main`, commit dapat memakai penanda `[safe-restart]`: workflow hanya mengunggah AMX hasil build sukses, lalu meminta graceful restart jika query publik mengonfirmasi server REPUBLIK ROLEPLAY dan jumlah pemain 0. Jika ada pemain, restart dilewati.
- Pastikan GitHub Actions secret `BR9LO_API_KEY` tersedia sebelum menerbitkan release.

## Koneksi pemain Android dan PC

Gamemode ini berjalan di sisi server dan tidak membedakan pemain berdasarkan perangkat. Pemain Android yang memakai client SA-MP kompatibel dapat bergabung ke server yang sama dengan pemain PC; tidak perlu membuat gamemode Android terpisah.

### Konfigurasi server untuk koneksi internet
- `lanmode 0`, `port 7803`, dan `query 1` harus aktif. Port ini disamakan dengan alamat server Br9lo yang digunakan proyek: `45.154.98.154:7803`.
- `announce 1` mengizinkan server diumumkan ke master list, tetapi koneksi langsung tetap bergantung pada IP publik, port UDP, firewall, dan status hosting.
- Di panel Br9lo, pastikan alokasi port server benar-benar **UDP 7803**. Jika panel menetapkan port berbeda, gunakan port alokasi panel sebagai sumber kebenaran dan samakan `server.cfg`.
- Pastikan firewall/security group hosting mengizinkan koneksi masuk **UDP 7803**. SA-MP menggunakan UDP; membuka TCP saja tidak cukup.
- Berikan alamat `45.154.98.154:7803` kepada pemain. Jangan gunakan `127.0.0.1` atau IP lokal `192.168.x.x` untuk pemain dari jaringan luar.
- **Android dengan data seluler:** aktifkan data seluler, matikan Wi-Fi untuk uji jaringan luar, buka client SA-MP Android yang kompatibel, tambahkan server, lalu masukkan IP `45.154.98.154` dan port `7803`.
- **Android dan PC:** keduanya memakai alamat publik dan port UDP yang sama; gamemode tidak perlu versi terpisah untuk tiap perangkat.
- Jika pemain masih gagal terhubung lewat data seluler, periksa status server, alokasi UDP 7803 di panel, firewall hosting, dan kemungkinan pembatasan jaringan operator. `announce 1` saja tidak menjamin koneksi berhasil.

### Catatan kompatibilitas
- Gunakan client Android SA-MP yang kompatibel dengan protokol/runtime server yang dipasang (proyek ini menargetkan SA-MP 0.3.7-R2).
- Jangan memasang mod/plugin khusus PC sebagai syarat koneksi pemain Android. Fitur yang membutuhkan mod client khusus mungkin tidak tampil di HP.
- `announce 1` hanya membantu pencantuman di daftar server; koneksi langsung tetap bergantung pada IP, port UDP, firewall, dan dukungan client.
- Jangan membagikan password RCON. Ganti nilai placeholder `rcon_password` sebelum server dipublikasikan.

## Database dan backup

- Database utama: `scriptfiles/republic.db`.
- Tabel dan data katalog awal dibuat otomatis oleh `OnGameModeInit`.
- `sql/schema.sql` adalah referensi dokumentasi; gamemode tidak memerlukan langkah import manual untuk membuat tabel.
- Jangan pernah mengunggah database pemain ke repository publik.
- Backup database secara berkala. Untuk backup manual yang aman, hentikan server terlebih dahulu lalu salin file database.
- Uji pemulihan backup, bukan hanya pembuatan backup.

## Batasan dan checklist sebelum publik

Repository ini **belum dinyatakan production-ready**. Hal berikut harus diuji atau ditingkatkan sebelum menerima pemain umum:

- Compile commit terbaru dengan compiler yang benar-benar akan dipakai di server. Hasil compile dari commit lama tidak membuktikan commit terbaru bebas warning.
- Uji runtime multi-pemain untuk transaksi bersamaan, reconnect, disconnect mendadak, dan restart server.
- Verifikasi seluruh skenario kegagalan SQLite. Fungsi kompensasi mengembalikan state jika memungkinkan, tetapi bukan pengganti transaksi SQLite atomik.
- Uji semua dialog, tombol, checkpoint, interior, kendaraan, dan command dengan akun berlevel berbeda.
- Tinjau ulang balancing ekonomi, harga aset, upah, cooldown, dan batas saldo.
- Tambahkan backup otomatis terjadwal dan prosedur pemulihan.
- Lengkapi pengujian keamanan untuk login, spam command, penyalahgunaan admin, exploit uang/item, serta validasi input/jarak.
- Siapkan monitoring uptime, firewall, proteksi DDoS dari penyedia hosting, dan prosedur update/rollback.
- Sistem anti-cheat khusus, panel web, pembayaran eksternal, multi-slot karakter, serta fitur roleplay tambahan belum menjadi bagian yang bisa dianggap selesai hanya dari source saat ini.

## Informasi keamanan

- Jangan gunakan password RCON bawaan atau password yang sama dengan akun lain.
- Jangan kirim password, token, atau database akun ke chat maupun repository publik.
- Berikan akses repository hanya kepada pihak yang memang perlu.
- Gunakan server uji terpisah sebelum mengganti gamemode di server aktif.

## Lisensi

Bebas dimodifikasi untuk proyek REPUBLIK ROLEPLAY.

## AI error monitor

See [AI_ERROR_AUTOFIX.md](AI_ERROR_AUTOFIX.md) for the scheduled error monitor, ChatGPT API setup, validation limits, and safe Br9lo deployment behavior.

## Pemeriksaan koneksi Br9lo / SA-MP

- Endpoint publik tetap `45.154.98.154:7803/UDP`.
- Query SA-MP yang berhasil hanya membuktikan paket query dijawab; itu belum membuktikan sesi gameplay stabil.
- Deploy gamemode melalui GitHub Actions tidak otomatis me-restart proses hosting kecuali workflow safe-restart diizinkan oleh pemeriksaan status dan jumlah pemain.
- Saat pemain terputus, periksa `reason`, `[RP-NETWORK]`, statistik packet loss, durasi koneksi, dan resource state Br9lo.
- Jangan menghapus database atau mengubah alokasi port ketika menelusuri timeout.


### Aktivasi diagnostik jaringan terbaru

Build diagnostik jaringan hanya boleh diaktifkan melalui deploy terverifikasi dan safe restart apabila API Br9lo melaporkan `running`, query publik mengidentifikasi REPUBLIK ROLEPLAY, dan jumlah pemain aktif nol. Setelah restart, status harus tetap `running` pada tiga pemeriksaan berturut-turut.


Pemeriksaan lanjutan 8 Desember 2026: setelah diagnostik jaringan diunggah, verifikasi kembali status Br9lo dan log disconnect terbaru sebelum menyatakan masalah timeout selesai.


## Audit direktori GPS

Inventaris fasilitas Las Venturas, koordinat yang sudah tercatat, serta kekurangan yang belum boleh dianggap selesai ada di [docs/gps-audit-las-venturas.md](docs/gps-audit-las-venturas.md). Dokumen ini membedakan bangunan, titik area, terminal bandara, dan kotak pos agar tidak salah diberi label sebagai kantor pos atau terminal bus.

## HUD Android dan PC

- Layout Android menempatkan panel Vital Status di area kanan bawah dan mempertahankan area tengah layar tetap lega.
- Layout PC widescreen tetap menggunakan koordinat terpisah; perubahan Android tidak boleh menggeser layout PC.
- Setelah deployment, verifikasi visual tetap harus dilakukan melalui screenshot gameplay Android landscape. Query UDP server bukan bukti bahwa HUD baru sudah tampil.

Pembaruan deployment 9 Desember 2026: AMX hasil build commit `6f7b4ec` telah diunggah dan diverifikasi di `/gamemodes/republik.amx`; backup AMX lama juga diverifikasi. Restart pertama dilewati karena panel Br9lo melaporkan status `starting`. Restart ulang hanya boleh dilakukan setelah status hosting kembali `running` dan query publik mengonfirmasi 0 pemain.

## Android HUD redesign

The Android landscape HUD uses a compact identity panel, centered server branding, a separate connection indicator, a centered notification feed, and a reduced Vital Status panel in the lower-right gameplay-safe area. Vital Status labels, bars, and percentages use separate columns to avoid the right-side action controls. PC coordinates remain in their separate conditional layout. Login, spawn, GPS, and account data logic are not changed by this HUD-only layout pass.

## Android landscape HUD safe-area layout

- Player identity, level, wallet, bank, and profession are arranged to the right of the minimap rather than across it.
- Server branding and online/ping information are grouped at the top center.
- Notification feed is placed below the identity block.
- Vital Status is compact in the lower-right safe area, with separate label, bar, and percentage columns. Its right edge stops before the native run control, and its vertical position clears the flex/action controls and footer.
- Android quick-help text is hidden so it cannot overlap the bottom footer or mobile controls. The PC quick-help layout remains available.
- PC HUD coordinates remain separately selected; login, spawn, GPS, account, and character state logic are unchanged.

## HUD layout refresh (Android + PC)

- Android: keep the identity block to the right of the top-left minimap, place notifications below the identity block, and move the compact Vital Status panel to the lower-left safe area. This avoids the right-side native touch controls and keeps the center play area clearer.
- Android Vital Status uses separate label, bar, and percentage columns within the 640x448 SA-MP textdraw canvas; its panel is bounded at x=250 and y=401.
- PC: retain the separate wide layout, with Vital Status in the lower-right and the native radar in the lower-left.
- The selected layout is loaded from the account's `rp_hud_settings` row and recreated on login. SA-MP Pawn does not expose the connected client's screen resolution or device class, so true device auto-detection cannot be guaranteed server-side; players can select `/hud android` or `/hud pc` once and the choice is persisted.
- Login, spawn, character persistence, and GPS behavior are unchanged by this HUD-only refresh.
