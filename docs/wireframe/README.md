# Wireframe & Alur UI/UX NontonYuk

![Wireframe NontonYuk](wireframe_nontonyuk.png)

## 5 Layar Wajib

| No | Layar | Isi Utama |
|----|-------|-----------|
| 1 | **Login** | Logo, input Email & Password (validasi real-time), tombol Masuk, link ke Register, tombol "Lewati" ke katalog |
| 2 | **Register** | Input Nama, Email, Password, Konfirmasi Password, tombol Daftar |
| 3 | **Home** | AppBar (tema, Watchlist, akun), kotak pencarian, chip filter genre, grid kartu serial TV dari TVMaze (Shimmer saat loading, tombol "Coba Lagi" saat error, pesan saat hasil kosong) |
| 4 | **Detail** | Poster besar, judul, rating, genre, status, jadwal tayang, network, sinopsis, tombol "Simpan ke Watchlist" + dialog catatan pribadi |
| 5 | **Watchlist Saya** | Info email akun + tombol Logout, daftar serial tersimpan di Cloud Firestore (real-time, per `uid`) beserta catatan & tombol Hapus |

## Alur Navigasi

- Login/Register sukses (FirebaseAuth) → **Home**
- Klik kartu di Home → **Detail** via `Get.toNamed(Routes.DETAIL, arguments: show)`
- Klik "Simpan ke Watchlist" → Firestore *create* → tampil di **Watchlist Saya**
- Belum login lalu buka Watchlist atau tap Simpan → dicegat **AuthMiddleware** → `/login`, lalu kembali setelah login berhasil
- Logout di Watchlist → `AuthService.to.logout()` → kembali ke **Login**
