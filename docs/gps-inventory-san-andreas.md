# Inventaris GPS REPUBLIK ROLEPLAY — San Andreas

Pembaruan: 8 Desember 2026  
Source utama: `gamemodes/republik.pwn`

## Ringkasan cakupan yang terukur dari source

- **211 alias unik** pada direktori `/gps` (termasuk `off` dan alias aset/pekerjaan dinamis).
- **201 titik koordinat literal** yang memakai helper `SetCityGPSPoint`.
- **2 titik peta langsung tambahan** (Ganton dan Bandara Los Santos).
- **40 halte bus**: `/gps halte1` sampai `/gps halte40`.
- **8 rumah sakit/medis**.
- **3 markas kepolisian**.
- **4 pos pemadam kebakaran**.
- **2 City Hall** pada peta dasar (Los Santos dan San Fierro).
- **2 gedung pengadilan Las Venturas**.
- **5 stasiun/yard kereta**.
- **69 kotak pos** (bukan gedung kantor pos).
- **4 bank fisik** memiliki alias GPS: Las Venturas, Fort Carson, Las Barrancas, dan Palomino Creek. Ketiga koordinat bank pedesaan adalah referensi komunitas dan masih perlu verifikasi runtime.

Angka tersebut merupakan inventaris alias/perintah dan tidak berarti seluruh titik sudah diuji langsung dalam client.

## Layanan darurat dan pemerintahan

| Kategori | Alias GPS yang ada |
|---|---|
| Rumah sakit/medis | `hospitalallsaints`, `hospitaljefferson`, `hospitalsf`, `hospitallv`, `hospitalmontgomery`, `hospitalfortcarson`, `hospitalangelpine`, `hospitalelquebrados` |
| Kepolisian | `policels`, `policesf`, `policelv` |
| Pemadam kebakaran | `firels`, `firesf`, `firelv`, `fireairport` |
| City Hall | `cityhallls`, `cityhallsf` |
| Pengadilan Las Venturas | `courtlv`, `courtcomelot` |
| Perencanaan kota | `planninglv` |
| Bank yang sudah memiliki titik khusus | `banklv`, `bankfortcarson`, `banklasbarrancas`, `bankpalomino` |

Catatan:
- Tidak dibuat `cityhalllv`, karena peta dasar GTA San Andreas tidak menampilkan gedung City Hall Las Venturas. City Planning Department bukan City Hall.
- Dua titik pengadilan LV diberi alias terpisah karena keduanya gedung yang berbeda.
- Koordinat untuk setiap rumah sakit dan pemadam masih harus diperiksa sebagai akses masuk, bukan sekadar titik bangunan/area.

## Wilayah dan distrik

Direktori menyertakan tiga pusat kota (`losantos`, `sanfierro`, `lasventuras`), lima wilayah (`redcounty`, `flintcounty`, `whetstone`, `bonecounty`, `tierrarobada`) dan alias distrik/kota kecil di masing-masing kawasan.

Beberapa distrik/area penting yang sudah mempunyai alias:
- Los Santos: Downtown, Idlewood, East Beach, Vinewood, Glen Park, Las Colinas, El Corona, Little Mexico, Commerce, Market, Mulholland, Willowfield, Ocean Docks, Jefferson, Temple, Rodeo, Richman, dan Santa Maria Beach.
- San Fierro: Doherty, Chinatown, Financial, Garcia, Esplanade, Santa Flora, Calton Heights, Juniper Hollow/Hill, King's, Foster Valley, Easter Basin, Esplanade East, Ocean Flats, dan area lain.
- Las Venturas: The Strip, Blackfield, Caligula's, Come-A-Lot, Redsands West, Roca Escalante, Prickle Pine, Creek, Spinybed, Old Venturas Strip, dan Pilgrim.
- Countryside/desert: Angel Pine, Bayside, Fort Carson, Montgomery, Dillimore, Blueberry dan pusat wilayah terkait.

Titik distrik adalah pusat area, bukan titik pintu layanan atau alamat bangunan.

## Transportasi

| Fasilitas | Alias |
|---|---|
| Bandara Los Santos | `bandara`, `terminalbandarals` |
| Bandara San Fierro | `terminalbandarasf` |
| Bandara Las Venturas | `bandaralv`, `gerbanglv`, `terminallv` |
| Kereta Los Santos | `marketstation`, `unitystation` |
| Kereta Las Venturas | `yellowbell`, `lindenstation`, `sobell` |
| Halte bus publik | `halte1`–`halte40` |

`terminallv` adalah terminal bandara. Itu bukan terminal bus antarkota. Tidak ada alias terminal bus LV yang ditambahkan tanpa bangunan/koordinat terverifikasi.

## Kotak pos dan bank

Kotak pos publik memiliki banyak alias di Los Santos, San Fierro, Bayside dan Las Venturas. Kotak pos tidak disamakan dengan kantor pos; source belum memiliki koordinat gedung kantor pos LV yang dapat dipastikan.

Untuk bank, source memiliki `/gps banklv`, `/gps bankfortcarson`, `/gps banklasbarrancas`, dan `/gps bankpalomino`. Daftar bisnis GTA SA menyebut bank fisik lainnya, termasuk Credit and Commerce Bank di Rodeo, Fort Carson Bank, Las Barrancas Bank, dan Palomino Creek Bank. Titik koordinat bangunan/akses mereka belum dimasukkan. American Bank of Los Santos disebut melalui iklan radio, tetapi tidak memiliki gedung fisik yang dapat dituju pada peta.

Koordinat bank pedesaan memakai referensi waypoint publik: Fort Carson `-180.5114, 1133.1048, 19.7421` dan Las Barrancas `-828.1237, 1503.1181, 19.6347` tercatat pada skrip lokasi komunitas; Palomino Creek `2306.333984375, -15.3912973403931, 26.7495651245117` tercatat pada daftar teleport komunitas. Ketiga titik tidak diklaim sebagai koordinat pintu hasil IPL langsung; periksa di game sebelum dipakai untuk navigasi warga.
 
Daftar nama dan keberadaan bank: [Businesses in GTA San Andreas](https://thegta.wiki/wiki/businesses-in-gta-san-andreas/). Referensi koordinat: [Fort Carson/Las Barrancas bank waypoints](https://pastebin.ca/118586), [Palomino Creek bank waypoint](https://www.gta.ru/forums/gta_san_andreas/koordinati_dlya_teleportov-84820/).

## Validasi koordinat dan ikon

- Helper `SetCityGPSPoint` menolak X/Y di luar rentang -3000 sampai 3000 dan Z di luar rentang -1000 sampai 2000 sebelum ikon GPS kota dipasang.
- Icon GPS kota memakai ID 51; GPS dispatch darurat memakai ID 50. Perintah `/gps off` tidak boleh menghapus marker dispatch.
- Saat slot pemain terhubung kembali, marker kota ID 51 dibersihkan agar tidak tertinggal dari sesi sebelumnya.
- Tes Python statis memeriksa batas koordinat literal, 40 halte, daftar fasilitas, kotak pos, alias dua courthouse, dan pemisahan marker kota/dispatch.
- HUD kebutuhan dan bantuan cepat berada di dalam kanvas virtual 640×448.

## Pekerjaan yang belum boleh ditandai selesai

1. Dapatkan dan verifikasi koordinat pintu/akses untuk bank Rodeo, Fort Carson, Las Barrancas, dan Palomino Creek.
2. Pastikan apakah ada kantor pos fisik atau terminal bus yang perlu dimasukkan; jangan menyimpulkan hanya dari kotak pos/terminal bandara.
3. Uji titik rumah sakit, pemadam, bank dan kantor polisi dalam client Android dan PC; periksa elevasi, interior, virtual world, dan akses jalan.
4. Periksa visual HUD pada berbagai rasio layar Android dan PC; tes koordinat statis tidak membuktikan render visual.
5. Jalankan uji sesi server penuh untuk login/spawn, GPS kerja/dispatch, reconnect, serta pergantian slot pemain.

## Bukti build

Build Pawn terakhir yang telah diperiksa pada saat audit sebelumnya: 0 compiler diagnostics, tes login/spawn/GPS berhasil, artifact `republik-roleplay-amx` terunggah. Setiap perubahan berikutnya tetap harus melewati workflow build baru sebelum dipakai di server.


## Katalog perintah lengkap

Semua 211 alias unik yang ditemukan langsung dari source, termasuk koordinat statis dan alias dinamis, dicantumkan pada [Katalog Perintah GPS](gps-command-catalog.md).