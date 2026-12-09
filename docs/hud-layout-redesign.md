# REPUBLIK ROLEPLAY — HUD Layout v2

## Tujuan
Merombak komposisi HUD pemain menjadi lima zona visual yang terpisah dan konsisten untuk preset PC widescreen serta Android compact. Koordinat mengacu pada bidang TextDraw SA-MP 640 × 480.

## Peta zona
| Zona | Area | Isi |
|---|---|---|
| 1 | Kiri atas, x 18–292 | Profil, level, dompet, bank, profesi |
| 2 | Atas tengah, berpusat di x 390 | Branding server, status, jumlah pemain, ping |
| 3 | Kanan bawah, x 395–635 | Lapar, haus, kesehatan, stamina, progress bar, persentase |
| 4 | Kiri tengah, x 18–340 | Notifikasi kota |
| 5 | Bawah tengah (PC saja) | Pintasan /MENU, /STATS, /HELP |

## Grid Vital Status
| Preset | Atas panel | Baris pertama | Jarak baris | Bawah panel |
|---|---:|---:|---:|---:|
| Android compact | 264 | 284 | 14 | 339 |
| PC widescreen | 324 | 341 | 20 | 425 |

Label, progress bar dan persentase memakai satu grid per preset. Pada Android, panel berakhir di y=339 untuk menyisakan area tombol sentuh kanan-bawah; preset PC memakai panel yang lebih rendah. Lebar isi progress bar dibatasi agar tidak keluar dari latar.

## Siklus hidup
- CreatePlayerHUD membuat semua elemen tersembunyi.
- UpdatePlayerHUD menyinkronkan data dan menampilkan HUD hanya saat pemain sudah login serta HUD aktif.
- ApplyPlayerHUDLayout menghancurkan seluruh elemen PlayerTextDraw lama, membuat set baru sesuai preset dan melakukan satu kali sinkronisasi.
- Pilihan /hud android atau /hud pc tetap disimpan per akun melalui tabel rp_hud_settings.
- Konten dan warna notifikasi aktif dipulihkan setelah layout dibuat ulang.

## Batasan teknis
- Server menyediakan dua preset yang dipilih pemain dan disimpan per akun. Gamemode tidak mengasumsikan dapat mendeteksi resolusi atau sistem operasi klien secara akurat.
- Radar/minimap dan ikon GPS dari SetPlayerMapIcon merupakan elemen peta bawaan klien SA-MP, bukan PlayerTextDraw. HUD ini tidak memindahkan radar/minimap. Slot ikon GPS kota dan dispatch tetap dipertahankan.
- Posisi layout diubah dengan menghancurkan lalu membuat ulang PlayerTextDraw; kode tidak memanggil native PlayerTextDrawSetPos yang tidak tersedia pada target SA-MP 0.3.7.

## Pengujian
tests/test_responsive_hud.py memeriksa pembagian zona, koordinat vital, grid baris, batas progress bar, notifikasi, sinkronisasi data serta siklus pembuatan ulang. tests/test_hud_preference_persistence.py memastikan preset yang disimpan tetap dimuat per akun.
