# REPUBLIK ROLEPLAY AI Monitoring Center

Dashboard monitoring SA-MP dengan:
- Query UDP SA-MP untuk status online, hostname, jumlah pemain, kapasitas, gamemode, bahasa, dan password protection.
- Asisten AI melalui OpenAI API.
- Konteks source dari GitHub repository `Faisalsal6/king-alow`.
- Secret disimpan di environment server; tidak ada API key di browser.

## Menjalankan lokal

1. Gunakan Node.js 20 atau lebih baru.
2. Salin `.env.example` menjadi `.env`.
3. Isi `SAMP_HOST` dengan IP server yang dapat dijangkau dari mesin dashboard. Jika dashboard berada di mesin berbeda, jangan gunakan 127.0.0.1.
4. Isi `OPENAI_API_KEY`, `DASHBOARD_TOKEN` (random panjang), dan opsional `GITHUB_TOKEN`.
5. Jalankan `npm start`.
6. Buka `http://localhost:3000`.

Tidak memerlukan npm dependency eksternal.

## Variabel lingkungan

- `SAMP_HOST`, `SAMP_PORT`: alamat UDP query SA-MP (default port 7803).
- `OPENAI_API_KEY`: API key OpenAI untuk AI assistant.
- `OPENAI_MODEL`: model API yang tersedia pada akun/project OpenAI.
- `GITHUB_OWNER`, `GITHUB_REPO`, `GITHUB_BRANCH`: sumber kode yang dibaca AI.
- `GITHUB_TOKEN`: opsional; gunakan token dengan akses baca minimum ke repo privat.
- `DASHBOARD_TOKEN`: token admin untuk melindungi endpoint AI.

## Keamanan penting

- Jangan commit file `.env` atau token.
- Gunakan HTTPS dan batasi akses dashboard melalui firewall, VPN, atau reverse proxy dengan autentikasi.
- Jangan expose RCON password ke frontend atau AI.
- Endpoint AI hanya membaca file GitHub; tidak melakukan commit, mengubah source, atau menjalankan perintah server.
- AI API usage dapat menimbulkan biaya terpisah dari langganan ChatGPT.
- Jangan publikasikan dashboard admin tanpa autentikasi tambahan dan rate limiting.

## Batasan versi awal

Dashboard membaca status dasar lewat protokol query SA-MP. CPU/RAM, uptime proses, log runtime, daftar nama pemain lengkap, dan kontrol start/stop/restart memerlukan agent server yang terautentikasi dan integrasi khusus panel hosting. Belum ada aksi kontrol server di versi awal.

## Aplikasi mobile REPUBLIK ROLEPLAY

PWA pendamping tersedia di `/app.html` setelah monitoring center dijalankan. Aplikasi menampilkan status server dari endpoint `/api/server` dan menyediakan kerangka navigasi Beranda, Komunitas, Akun, Layanan, serta Admin.

- Pengujian: `npm test`
- Pemeriksaan sintaks: `node --check server.js`, `node --check public/app.js`, dan `node --check public/sw.js`.
- Panduan integrasi akun/karakter dan keamanan API: [MOBILE_API_CONTRACT.md](./MOBILE_API_CONTRACT.md).

Login pemain, statistik karakter, tiket laporan, berita dinamis, dan moderasi admin belum diaktifkan sampai API autentikasi dan otorisasi tersedia. Jangan menghubungkan browser langsung ke SQLite gamemode atau menaruh secret di file publik.
