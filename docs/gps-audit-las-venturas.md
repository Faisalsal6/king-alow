# Audit GPS Las Venturas — 8 Desember 2026

Dokumen ini mencatat cakupan perintah GPS Las Venturas yang ditemukan pada `gamemodes/republik.pwn`. Koordinat adalah titik acuan peta GTA: San Andreas yang sudah tertulis di source; belum berarti akses jalan, elevasi, atau posisi ikon telah diuji langsung di server.

## Fasilitas yang sudah memiliki perintah GPS

| Perintah | Lokasi / fungsi | Koordinat X, Y, Z | Catatan |
|---|---|---:|---|
| `/gps lasventuras` | Pusat wilayah Las Venturas | 1933.0, 1795.0, 20.0 | Titik area |
| `/gps banklv` | Bank Las Venturas | 2458.30, 2386.70, 9.8750 | Titik bangunan; perlu cek pintu masuk |
| `/gps policelv` | Las Venturas Police Headquarters | 2286.8997, 2424.5122, 10.8203 | Titik bangunan |
| `/gps hospitallv` | Las Venturas Hospital | 1581.2, 1776.4, 10.9 | Titik bangunan |
| `/gps firelv` | Las Venturas Fire Station | 1755.43, 2107.43, 12.95 | Titik bangunan |
| `/gps courtlv` | Las Venturas Court House | 2416.95, 2472.66, 39.14 | Titik area; perlu cek akses/elevasi |
| `/gps planninglv` | City Planning Department | 2412.60, 1123.81, 9.85 | Pintu luar; bukan balai kota |
| `/gps bandaralv` | Area bandara Las Venturas | 1695.99, 1445.79, 13.35 | Titik area |
| `/gps terminallv` | Terminal bandara Las Venturas | 1291.28, 1610.55, 29.94 | Titik bangunan terminal |
| `/gps gerbanglv` | Koridor akses gerbang bandara LV | 1583.98, 1516.72, 13.33 | Bukan terminal |
| `/gps freightlv` | LVA Freight Depot | 1584.19, 1115.35, 10.21 | Titik area kargo |
| `/gps yellowbell` | Yellow Bell Station | 1438.09, 2656.82, 11.45 | Stasiun kereta |
| `/gps lindenstation` | Linden Station | 2842.00, 1303.98, 11.45 | Stasiun kereta |
| `/gps sobell` | Sobell Rail Yards | 2778.26, 1730.91, 11.44 | Area/stasiun rel |
| `/gps kotakposlv1` | Kotak pos LVA Freight Depot 1 | 1437.70, 1179.92, 10.41 | Kotak pos, bukan kantor pos |
| `/gps kotakposlv2` | Kotak pos LVA Freight Depot 2 | 1559.28, 1041.86, 10.41 | Kotak pos, bukan kantor pos |
| `/gps kotakposlv3` | Kotak pos Blackfield | 1116.16, 1363.60, 10.43 | Kotak pos, bukan kantor pos |
| `/gps kotakposlv4` | Kotak pos Blackfield Chapel | 1557.70, 768.63, 10.41 | Kotak pos, bukan kantor pos |
| `/gps kotakposlvd1`–`/gps kotakposlvd11` | 11 kotak pos Prickle Pine | Ada di source | Kotak pos, bukan kantor pos |
| `/gps halte1`–`/gps halte40` | 40 halte bus publik | Ada di source | Sebaran San Andreas; sebagian berada di LV |

## Distrik Las Venturas yang sudah terdaftar

`strip`, `blackfield`, `caligula`, `comealot`, `redsandswest`, `rocaescalante`, `pricklepine`, `creek`, `spinybed`, `oldventurasstrip`, dan `pilgrim`.

## Hal yang tidak boleh dianggap selesai

1. **Balai Kota Las Venturas:** source belum memiliki titik yang terverifikasi sebagai bangunan bernama City Hall di Las Venturas. `planninglv` adalah City Planning Department dan tidak boleh diberi label sebagai balai kota.
2. **Kantor pos Las Venturas:** source memiliki kotak-kotak pos publik, tetapi belum ada bukti bangunan kantor pos/branch post office tersendiri. Kotak pos tidak boleh dilabeli sebagai kantor pos.
3. **Terminal transportasi umum:** `terminallv` menunjuk terminal bandara, bukan terminal bus antarkota. Jangan menyamakan keduanya.
4. **Verifikasi runtime:** semua titik masih perlu diperiksa dalam game untuk memastikan ikon berada di permukaan yang benar, tidak di atap/air/interior, dan dapat dicapai melalui jalan.
5. **Kelengkapan:** daftar ini adalah inventaris yang sudah ditemukan di source, bukan klaim bahwa seluruh fasilitas kota sudah tercakup.

## Referensi

- Source gamemode: [gamemodes/republik.pwn](../gamemodes/republik.pwn)
- Peta koordinat San Andreas: https://citwiki.com/CITtools/InteractiveMap/coordinates/
- City Planning Department Las Venturas: https://gta.fandom.com/wiki/Las_Venturas_City_Planning_Department
- Linden Station: https://thegta.wiki/wiki/linden-station/
- Yellow Bell Station: https://thegta.wiki/wiki/yellow-bell-station/
