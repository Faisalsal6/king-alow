# Kandidat Deployment REPUBLIK ROLEPLAY — 8 Desember 2026

Dokumen ini menjadi catatan pra-deployment untuk commit main setelah perbaikan GPS, HUD, dan alur navigasi pekerjaan.

## Bukti build sebelum deployment

- Workflow Pawn untuk commit `4a6309bb19319fcdc4033657bf1e4a1ea2afeb41` berstatus sukses.
- Regresi otomatis: 19 tes lulus, termasuk login/spawn, 40 halte, fasilitas publik, koordinat GPS, pemulihan GPS kerja, tiga waypoint bank pedesaan, pemisahan ikon dispatch, dan batas HUD.
- `sampctl build` selesai dengan 0 compiler diagnostics.
- Artifact `republik-roleplay-amx` berhasil diunggah ke GitHub Actions.

## Pemeriksaan endpoint sebelum deployment

Probe SA-MP UDP dari GitHub Actions berhasil menerima paket info yang valid:
- Endpoint: `45.154.98.154:7803`
- Hostname: `REPUBLIK ROLEPLAY | Indonesian Roleplay`
- Pemain pada saat pemeriksaan: `0/1000`

Probe ini membuktikan query UDP publik dapat dijangkau dari runner GitHub, bukan bukti bahwa setiap operator seluler/klien Android dapat masuk ke gameplay.

## Pengaman deployment yang dipakai

Commit ini memicu workflow `Pawn build` dengan penanda `[safe-restart]`.
1. Build harus lolos sebelum job upload berjalan.
2. AMX diunggah ke Br9lo dan ukuran file diverifikasi melalui Client API.
3. Restart hanya diminta bila Br9lo melaporkan server `running`, query UDP mengidentifikasi hostname REPUBLIK ROLEPLAY, dan jumlah pemain tepat 0.
4. Jika kondisi tersebut tidak terpenuhi, workflow harus melewati restart dan tidak memutus sesi pemain.
5. File upload saja tidak berarti client runtime sudah diuji.

## Pekerjaan yang masih terbuka setelah deployment

- Verifikasi visual seluruh titik GPS dan pintu masuk pada client Android dan PC.
- Tes login, spawn, reconnect, transaksi, dan gameplay multi-pemain di server yang benar-benar berjalan.
- Uji join melalui jaringan data seluler dari perangkat Android; probe UDP tidak menguji jalur join pemain.
- Bank Rodeo/Credit and Commerce Bank tetap belum memiliki titik XYZ yang bisa dibuktikan.
- Titik bank Fort Carson, Las Barrancas, dan Palomino Creek memakai referensi waypoint komunitas dan masih perlu pemeriksaan langsung di game.

**Status:** kandidat build/deployment, bukan deklarasi production-ready. Status akhir upload dan restart ditentukan oleh hasil workflow GitHub Actions.
