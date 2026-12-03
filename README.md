# NontonYuk 📺

**NontonYuk** adalah aplikasi watchlist serial TV. Pengguna bisa menjelajahi serial populer, mencari judul, membaca sinopsis, jadwal tayang, dan daftar episode, lalu menyimpan serial ke **Watchlist pribadi** beserta catatan di Cloud Firestore.

> Proyek Akhir Mandiri Bootcamp Flutter, tema **Opsi 2: Hiburan TV**, memakai [TVMaze Public API](https://www.tvmaze.com/api) (gratis, tanpa API key).

| Info | Keterangan |
|------|------------|
| Nama Aplikasi | NontonYuk |
| Package | `com.rafifhamzah.nontonyuk_app` |
| Arsitektur | GetX MVVM (`core`, `data`, `modules`, `routes`) |
| REST API | TVMaze (`https://api.tvmaze.com`) via **Dio** |
| Backend | Firebase Authentication (Email/Password) + Cloud Firestore |
| APK Rilis | [`app-arm64-v8a-release.apk`](https://github.com/RafifHamzah/nontonyuk_app/releases/latest) |
| Wireframe | [`docs/wireframe`](docs/wireframe/README.md) |

## Screenshot

| Login | Home | Detail | Watchlist Saya |
|:-----:|:----:|:------:|:--------------:|
| <img src="docs/screenshots/01_login.png" width="180"> | <img src="docs/screenshots/02_home.png" width="180"> | <img src="docs/screenshots/03_detail.png" width="180"> | <img src="docs/screenshots/04_watchlist.png" width="180"> |

| Validasi Form | Dark Mode + Filter Genre + Search | Mode Offline (Hive) |
|:-------------:|:---------------------------------:|:-------------------:|
| <img src="docs/screenshots/07_validasi.png" width="180"> | <img src="docs/screenshots/05_dark_filter.png" width="180"> | <img src="docs/screenshots/06_offline.png" width="180"> |

## Fitur

### Komponen Wajib
1. **Wireframe & alur UI/UX**: 5 layar + panah navigasi di [`docs/wireframe/`](docs/wireframe/README.md).
2. **Arsitektur GetX MVVM**: state dikelola `GetxController` + `Obx`, tanpa `setState` untuk logika bisnis.
3. **Login & Register**
   - `TextEditingController` di `LoginController` / `RegisterController`.
   - Validasi real-time `GlobalKey<FormState>`: email valid, kata sandi min. 6 karakter, tidak boleh kosong, konfirmasi sandi harus sama.
   - Terhubung ke **Firebase Authentication** lewat `AuthService`.
   - Loading di tombol + pesan error/sukses bahasa Indonesia via `Get.snackbar`.
4. **Home (REST API & Pencarian)**
   - Alur data `DioClient` → `ShowRemoteDataSource` → `ShowRepository` → `HomeController` (tidak ada data dummy).
   - 3 kondisi via `Obx`: **Shimmer** saat loading, pesan + tombol **Coba Lagi** saat error, pesan ramah saat hasil kosong.
   - **Pencarian** dengan debounce 500 ms (`/search/shows?q=`).
   - Tombol AppBar menuju **Watchlist Saya** dan status akun.
5. **Detail & AuthMiddleware**
   - Navigasi `Get.toNamed(Routes.DETAIL, arguments: show)`.
   - Poster besar, judul, rating, status, bahasa, durasi, genre, jadwal tayang, network, sinopsis, dan episode terbaru (`/shows/{id}/episodes`).
   - Aksi **Simpan ke Watchlist** + dialog catatan pribadi.
   - **`AuthMiddleware`**: buka Watchlist atau tekan Simpan saat belum login → dicegat ke `/login`, lalu otomatis kembali ke halaman tujuan setelah login berhasil.
6. **Watchlist Saya (Cloud Firestore) & Logout**
   - Koleksi `watchlist` disaring berdasarkan `uid` pengguna.
   - **Create** (simpan dari Detail), **Read real-time** (`snapshots()`), **Update** (ubah catatan), **Delete** (hapus dengan konfirmasi).
   - Info nama & email akun + tombol **Logout** (`AuthService.to.logout()`).
7. **APK rilis & Git rapi**: nama aplikasi & ikon kustom, izin `INTERNET`, `flutter build apk --split-per-abi`, riwayat branch per fitur.

### Fitur Bonus (+15)
- **Bonus A: Filter Kategori.** Chip genre disusun dinamis dari data API (urut dari yang terbanyak) dan tetap jalan bersama pencarian.
- **Bonus B: Offline Mode dengan Hive CE.** Daftar Home di-cache memakai `hive_ce` + `TypeAdapter` hasil `build_runner` (`show_model.g.dart`). Saat mode pesawat, daftar terakhir tetap tampil (ada banner "Mode offline") dan pencarian mencari di cache. Poster ikut tersimpan oleh `cached_network_image`.
- **Bonus C: Dark & Light Mode.** Ikon Matahari/Bulan di Home memanggil `Get.changeThemeMode(...)`, dan pilihan disimpan permanen di `SharedPreferences`.

## Endpoint TVMaze yang Dipakai

| Fungsi | Endpoint |
|--------|----------|
| Daftar awal (diurutkan berdasarkan popularitas) | `GET /shows?page=0` |
| Cari judul | `GET /search/shows?q={judul}` |
| Daftar episode di Detail | `GET /shows/{id}/episodes` |
| Filter genre | memakai field `genres` pada data show |

Semua field opsional (`image`, `rating.average`, `summary`, `network`, `schedule`) ditangani null-safe dengan fallback, jadi serial tanpa gambar tidak memicu layar merah.

## Struktur Folder

```
lib/
├── main.dart
├── firebase_options.dart
├── hive_registrar.g.dart
└── app/
    ├── core/
    │   ├── middleware/   auth_middleware.dart
    │   ├── network/      dio_client.dart, dio_exception.dart, result.dart
    │   ├── services/     auth_service.dart, theme_service.dart
    │   ├── theme/        app_colors.dart, app_theme.dart
    │   ├── utils/        validators.dart, text_utils.dart, snackbar_helper.dart
    │   └── widgets/      show_poster.dart, state_view.dart, note_dialog.dart, ...
    ├── data/
    │   ├── bindings/     show_repository_binding.dart, watchlist_repository_binding.dart
    │   ├── local/        show_local_datasource.dart (Hive CE)
    │   ├── models/       show_model.dart (+ .g.dart), episode_model.dart, watchlist_item_model.dart
    │   ├── remote/       show_remote_datasource.dart, watchlist_remote_datasource.dart
    │   └── repository/   show_repository.dart, watchlist_repository.dart
    ├── modules/
    │   ├── login/        bindings, controllers, views
    │   ├── register/     bindings, controllers, views
    │   ├── home/         bindings, controllers, views, widgets
    │   ├── detail/       bindings, controllers, views, widgets
    │   └── saved/        bindings, controllers, views, widgets  (Watchlist Saya)
    └── routes/           app_pages.dart, app_routes.dart
```

## Cara Menjalankan

```bash
git clone https://github.com/RafifHamzah/nontonyuk_app.git
cd nontonyuk_app
flutter pub get
flutter run
```

Build APK rilis:

```bash
flutter build apk --release --split-per-abi
# hasil: build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

Generate ulang TypeAdapter Hive (jika `ShowModel` diubah):

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Konfigurasi Firebase
1. Project Firebase: `nontonyuk-rafif-2026` (dikonfigurasi lewat `flutterfire configure`).
2. **Authentication** → Sign-in method → aktifkan **Email/Password**.
3. **Firestore Database** → buat database, lalu deploy rules:
   ```bash
   firebase deploy --only firestore:rules
   ```
   Isi [`firestore.rules`](firestore.rules): setiap dokumen `watchlist` hanya bisa dibaca, dibuat, diubah, dan dihapus oleh pemilik `uid`-nya.

### Pengujian Lokal dengan Firebase Emulator (opsional)
```bash
firebase emulators:start --only auth,firestore
flutter run --dart-define=USE_FIREBASE_EMULATOR=true
```
Mode ini hanya aktif di build debug dan menghubungkan app ke emulator di `10.0.2.2`.

## Alur Git (Feature Branching)

| Branch | Isi Pekerjaan |
|--------|---------------|
| `docs/wireframe` | Wireframe 5 layar + README awal |
| `feat/setup-struktur` | Struktur folder GetX MVVM, tema, DioClient, konfigurasi Firebase |
| `feat/auth` | `AuthService`, modul Login & Register + validasi form |
| `feat/home-api` | Model, RemoteDataSource, Repository, Home (shimmer, error, search) |
| `feat/detail-firestore` | Detail, `AuthMiddleware`, Watchlist Firestore + Logout |
| `feat/bonus-opsional` | Filter genre, Hive CE offline cache, Dark/Light mode |
| `chore/release-apk` | Ikon & nama aplikasi, izin INTERNET, APK rilis, README |

Setiap branch di-merge ke `main` (`--no-ff`) setelah diuji, dan tidak dihapus supaya jejaknya terlihat di menu **Branches** dan **Insights → Network**.

---

Dibuat oleh **Rafif Hamzah**, Proyek Akhir Mandiri Bootcamp Flutter 2026.
