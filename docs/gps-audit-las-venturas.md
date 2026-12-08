# Audit GPS Las Venturas — 8 Desember 2026

Audit ini membedakan **titik objek bangunan**, **titik akses/ramp**, **titik area distrik**, **terminal bandara**, **halte bus**, dan **kotak pos**. Koordinat fasilitas utama yang disebut sebagai data objek dirujuk ke penempatan objek GTA San Andreas; titik lain tetap diberi status sesuai bukti yang tersedia. Semua titik masih perlu diuji langsung dalam game untuk memastikan akses jalan, elevasi, dan posisi ikon.

## Fasilitas publik dan titik layanan

| Perintah | Tujuan | Koordinat X, Y, Z | Dasar / catatan |
|---|---|---:|---|
| `/gps banklv` | Las Venturas Bank, Roca Escalante | 2458.30, 2386.70, 9.8750 | Posisi objek game 6966 `vegasNbank1` |
| `/gps policelv` | Las Venturas Police Headquarters | 2343.70, 2432.09, 11.39 | Ramp akses objek 7010 `vgnpolicecpark`; bukan origin gedung |
| `/gps hospitallv` | Las Venturas Hospital | 1581.2, 1776.4, 10.9 | Titik source; pintu masuk perlu uji runtime |
| `/gps firelv` | Las Venturas Fire Station | 1755.43, 2107.43, 12.95 | Titik source; pintu masuk perlu uji runtime |
| `/gps courtlv` | Las Venturas Court House, Roca Escalante | 2416.95, 2472.66, 39.14 | Posisi objek game 6871 `courthse_vgn` |
| `/gps courtcomelot` | Come-A-Lot Courthouse | 2477.39, 1043.23, 33.16 | Posisi objek game 8555 `vgsEcrthse`; alias baru |
| `/gps planninglv` | Las Venturas City Planning Department | 2412.60, 1123.81, 9.85 | Pintu luar Planning Department; bukan City Hall |
| `/gps freightlv` | LVA Freight Depot | 1584.19, 1115.35, 10.21 | Titik area kargo |
| `/gps bandaralv` | Area Las Venturas Airport | 1695.99, 1445.79, 13.35 | Titik area bandara |
| `/gps terminallv` | Terminal bandara Las Venturas | 1291.28, 1610.55, 29.94 | Terminal penerbangan; bukan terminal bus |
| `/gps gerbanglv` | Koridor akses gerbang bandara | 1583.98, 1516.72, 13.33 | Koridor gerbang; bukan terminal |
| `/gps yellowbell` | Yellow Bell Station | 1438.09, 2656.82, 11.45 | Stasiun kereta di Prickle Pine |
| `/gps lindenstation` | Linden Station | 2842.00, 1303.98, 11.45 | Stasiun kereta di Linden Side |
| `/gps sobell` | Sobell Rail Yards | 2778.26, 1730.91, 11.44 | Yard/area rel; bukan gedung terminal |

## Titik berbasis objek peta yang diperiksa

- Bank LV: objek 6966 `vegasNbank1`, X 2458.30, Y 2386.70, Z 9.88 — [data objek 6966](https://citwiki.com/CITtools/Objects/6966/).
- Akses/ramp kantor polisi LV: objek 7010 `vgnpolicecpark`, X 2343.70, Y 2432.09, Z 11.39 — [data objek 7010](https://citwiki.com/CITtools/Objects/7010/). Gedung utama objek 7009 ada di X 2326.84, Y 2463.51, Z 23.75 — [data objek 7009](https://citwiki.com/CITtools/Objects/7009/).
- LV Court House: objek 6871 `courthse_vgn`, X 2416.95, Y 2472.66, Z 39.14 — [data objek 6871](https://citwiki.com/CITtools/Objects/6871/).
- Come-A-Lot Courthouse: objek 8555 `vgsEcrthse`, X 2477.39, Y 1043.23, Z 33.16 — [data objek 8555](https://citwiki.com/CITtools/Objects/8555/).

Koordinat objek menunjukkan posisi model di peta, bukan otomatis titik pintu. Untuk kantor polisi, GPS memakai objek ramp akses agar tujuan lebih dekat ke area jalan.

## Distrik Las Venturas yang sudah terdaftar

`strip`, `blackfield`, `caligula`, `comealot`, `redsandswest`, `rocaescalante`, `pricklepine`, `creek`, `spinybed`, `oldventurasstrip`, dan `pilgrim`.

Direktori utama juga mencakup distrik Los Santos, San Fierro, Red County, Flint County, Whetstone, Bone County, Tierra Robada, dan kota kecil lain. Titik distrik merupakan pusat area, bukan alamat pintu masuk layanan.

## Kotak pos, kantor pos, halte, dan terminal

- Las Venturas memiliki perintah kotak pos `/gps kotakposlv1` sampai `kotakposlv4`, serta `/gps kotakposlvd1` sampai `kotakposlvd11` di Prickle Pine.
- Kotak pos publik bukan bangunan kantor pos/branch post office. Karena belum ada titik bangunan kantor pos Las Venturas yang dapat dibuktikan, alias `/gps kantorposlv` tidak dibuat.
- `/gps halte1` sampai `/gps halte40` tersedia untuk halte bus di San Andreas.
- `/gps terminallv` mengarah ke terminal bandara. Tidak ada terminal bus antarkota yang telah diverifikasi dari peta dasar, sehingga alias terminal bus tidak dibuat.

## Balai kota dan gedung pemerintahan

Peta dasar memiliki Los Santos City Hall dan San Fierro City Hall, tetapi tidak memiliki bangunan City Hall di Las Venturas. Karena itu source menyediakan `/gps cityhallls` dan `/gps cityhallsf`, tetapi tidak mengarang `/gps cityhalllv`. Las Venturas memiliki City Planning Department serta dua gedung pengadilan; ketiganya diberi nama sesuai fungsi sebenarnya.

Referensi:
- [Los Santos City Hall](https://thegta.wiki/wiki/los-santos-city-hall/)
- [San Fierro City Hall](https://thegta.wiki/wiki/san-fierro-city-hall/)
- [Las Venturas City Planning Department](https://gta.fandom.com/wiki/Las_Venturas_City_Planning_Department)
- [Las Venturas Court House](https://thegta.wiki/wiki/las-venturas-court-house/)
- [Come-A-Lot Courthouse](https://thegta.wiki/wiki/come-a-lot-courthouse/)

## Validasi kode dan pengujian yang masih diperlukan

Otomatisasi pada `tests/test_gps_directory.py` memeriksa:
- validasi batas koordinat sebelum ikon GPS kota dibuat;
- alias 40 halte bus;
- keberadaan alias fasilitas utama Las Venturas;
- kelompok alias kotak pos;
- semua koordinat GPS literal berada dalam batas dunia;
- pemisahan ID ikon GPS kota (51) dari dispatch darurat (50);
- reset ikon GPS saat slot pemain digunakan ulang;
- titik akses ramp kantor polisi serta gedung pengadilan Come-A-Lot.

Hal berikut tetap membutuhkan pengujian langsung di server/game:
1. Memeriksa setiap ikon pada client Android dan PC: posisi di permukaan yang benar, bukan di atap/air/interior, dan dapat dicapai melalui jalan.
2. Memverifikasi akses masuk rumah sakit dan stasiun pemadam; koordinat saat ini belum dipastikan sebagai pintu.
3. Menguji `/gps off` saat shift pekerjaan dan dispatch darurat aktif. GPS kota memakai ikon 51, sedangkan dispatch memakai ikon 50.
4. Memeriksa terminal bandara, koridor gerbang, dan halte agar tidak tertukar fungsi.
5. Tidak menambahkan City Hall, kantor pos, atau terminal bus LV tanpa titik bangunan yang benar-benar dapat diverifikasi.


## Catatan audit bank di seluruh San Andreas

Daftar bisnis GTA San Andreas mencantumkan beberapa bank fisik: Las Venturas Bank di Roca Escalante, Credit and Commerce Bank of San Andreas di Rodeo, Fort Carson Bank, Las Barrancas Bank, dan Palomino Creek Bank. American Bank of Los Santos disebut dalam iklan radio, tetapi tidak memiliki bangunan fisik yang dapat dituju pada peta. Source kini menyediakan titik GPS untuk Bank Las Venturas, Fort Carson Bank, Las Barrancas Bank, dan Palomino Creek Bank. Tiga koordinat pedesaan berasal dari referensi waypoint komunitas dan belum diklaim sebagai hasil ekstraksi IPL langsung; semuanya masih perlu verifikasi akses/pintu di dalam game. Credit and Commerce Bank di Rodeo belum memiliki titik XYZ yang dapat dibuktikan sehingga alias khususnya belum ditambahkan.

Referensi nama dan keberadaan bank:
- [Daftar bisnis dan bank GTA San Andreas](https://thegta.wiki/wiki/businesses-in-gta-san-andreas/)
- [Credit and Commerce Bank of San Andreas](https://thegta.wiki/wiki/credit-and-commerce-bank-of-san-andreas/)
- [Fort Carson Bank](https://thegta.wiki/wiki/fort-carson-bank/)
- [Palomino Creek Bank](https://thegta.wiki/wiki/palomino-creek-bank/)
- [American Bank of Los Santos](https://thegta.wiki/wiki/american-bank-of-los-santos/)


## Perbaikan GPS pekerjaan dan bank kota pedesaan

Perintah `/gps off` sekarang memeriksa apakah pemain sedang shift. Jika tujuan GPS kota sedang menggantikan ikon checkpoint pekerjaan, perintah tersebut memulihkan ikon 51 ke checkpoint shift yang sedang aktif. Jika ikon memang sudah menunjukkan checkpoint shift, ikon dipertahankan. Ikon dispatch darurat 50 tidak disentuh.

Alias bank tambahan pada source:

| Perintah | Koordinat X, Y, Z | Referensi | Status |
|---|---:|---|---|
| `/gps bankfortcarson` | -180.5114, 1133.1048, 19.7421 | [Waypoint komunitas](https://pastebin.ca/118586) | Perlu uji akses/pintu |
| `/gps banklasbarrancas` | -828.1237, 1503.1181, 19.6347 | [Waypoint komunitas](https://pastebin.ca/118586) | Perlu uji akses/pintu |
| `/gps bankpalomino` | 2306.333984375, -15.3912973403931, 26.7495651245117 | [Daftar teleport komunitas](https://www.gta.ru/forums/gta_san_andreas/koordinati_dlya_teleportov-84820/) | Perlu uji akses/pintu |

Koordinat di atas adalah referensi komunitas, bukan hasil ekstraksi IPL langsung. Credit and Commerce Bank di Rodeo belum diberi titik GPS karena sumber yang ditemukan hanya mengidentifikasi bangunannya berada di sebelah Grotti Dealership pada Mulholland Drive tanpa koordinat XYZ yang dapat dibuktikan. [Referensi bangunan bank](https://thegta.wiki/wiki/credit-and-commerce-bank-of-san-andreas/).
