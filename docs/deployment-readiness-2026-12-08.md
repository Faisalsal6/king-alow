# Status Build dan Deployment REPUBLIK ROLEPLAY — 8 Desember 2026

Dokumen ini merekam hasil build dan pengiriman AMX dari commit `a714e81f47752d730d0a40f7638d5729b7292d8e` melalui GitHub Actions.

## Hasil build

- Workflow: [Pawn build #812](https://github.com/Faisalsal6/king-alow/actions/runs/48086832708).
- Build Pawn: **berhasil**.
- Tes regresi: **19/19 lulus** (login/spawn, GPS, pemulihan GPS shift, bank pedesaan, pemisahan ikon dispatch, dan HUD).
- `sampctl build`: **0 compiler diagnostics**.
- Artifact `republik-roleplay-amx` berhasil dibuat dan disimpan di GitHub Actions.
- Tidak ada klaim bahwa pengujian statis membuktikan gameplay multi-pemain.

## Hasil pengiriman ke Br9lo

Job `Upload verified AMX to Br9lo` berstatus **success**:
- `UPLOAD: OK`
- Server API: `Republik Rolplay's Server`
- Path: `/gamemodes/republik.amx`
- Ukuran yang diverifikasi setelah upload: **2,742,632 byte**
- Catatan API: file berhasil diunggah; job upload sendiri tidak melakukan restart.

## Hasil pengaman restart

Job `Restart Br9lo only when the server is confirmed empty` selesai dengan sukses secara aman, tetapi **restart tidak dijalankan**:
- Br9lo melaporkan `current_state = starting`.
- Workflow menghasilkan `RESTART_SKIPPED` dan menolak mengirim perintah restart kedua saat hosting belum berstatus `running`.
- Dengan demikian tidak ada restart paksa, dan tidak ada klaim bahwa gamemode baru telah dimuat oleh proses server setelah upload.

## Pemeriksaan jaringan

Probe UDP publik yang dijalankan sebelum upload pada workflow yang sama menerima:
- Endpoint: `45.154.98.154:7803`
- Hostname: `REPUBLIK ROLEPLAY | Indonesian Roleplay`
- Pemain: `0/1000`

Pemeriksaan ini membuktikan query SA-MP publik menjawab dari runner GitHub pada waktu tersebut. Ini bukan bukti bahwa semua operator seluler/klien Android dapat bergabung ke gameplay, dan bukan verifikasi pasca-upload bahwa proses server telah memuat AMX baru.

## Langkah yang masih diperlukan sebelum produksi

1. Tunggu/pastikan panel Br9lo melaporkan status server `running`; jangan kirim restart tambahan saat status `starting`.
2. Periksa lagi query UDP publik dan hostname setelah server berstatus `running`.
3. Setelah server sehat dan jumlah pemain tetap 0, jalankan deployment terkontrol jika perlu untuk memastikan AMX baru dimuat.
4. Uji login dan spawn sungguhan, reconnect, transaksi SQLite, dispatch darurat, kendaraan, pekerjaan, dan beberapa pemain bersamaan.
5. Uji join dari client Android menggunakan data seluler dan dari client PC.
6. Periksa titik GPS serta layout HUD langsung pada kedua client. Tiga titik bank pedesaan masih memakai referensi waypoint komunitas; bank Rodeo belum memiliki koordinat XYZ yang terbukti.

## Status akhir

<badge>Source dan build terverifikasi</badge> <badge>AMX berhasil diunggah</badge> <badge>Restart ditahan aman</badge>

**Belum production-ready.** File AMX baru sudah berada pada path server dan ukurannya cocok, tetapi status hosting `starting` menyebabkan restart sengaja dilewati. Muatan AMX baru belum dapat dikonfirmasi aktif di dalam proses server. Pengujian visual/gameplay Android dan PC juga belum dilakukan.


## Permintaan aktivasi pembaruan

Pada 8 Desember 2026, pengguna meminta pembaruan dipasang ke file server. Deployment terkontrol berikutnya akan mengompilasi ulang source `main`, mengunggah `gamemodes/republik.amx`, lalu hanya meminta graceful restart jika pemeriksaan otomatis memastikan Br9lo berstatus `running`, identitas UDP cocok, dan jumlah pemain 0. Jika salah satu prasyarat gagal, restart harus dilewati; tidak boleh memaksa restart.
