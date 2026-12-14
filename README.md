# IT Quiz

<p>
  <img src="https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=FFFFFF" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart_3-0175C2?style=flat&logo=dart&logoColor=FFFFFF" alt="Dart 3" />
  <img src="https://img.shields.io/badge/Riverpod-2563EB?style=flat" alt="Riverpod" />
  <img src="https://img.shields.io/badge/GoRouter-047857?style=flat" alt="GoRouter" />
  <img src="https://img.shields.io/badge/Material_3-334155?style=flat" alt="Material 3" />
  <img src="https://img.shields.io/badge/100%25_Offline-B45309?style=flat" alt="100% Offline" />
</p>

Aplikasi kuis pengetahuan dasar Teknologi Informasi berbasis **Flutter (Android & iOS)** yang berjalan 100% offline. Menyediakan 20 soal pilihan ganda terstruktur, penyimpanan draf otomatis, pembahasan lengkap untuk setiap soal, riwayat skor lokal, serta dukungan tema Terang (*Pure Clean White*) dan Gelap (*Space Graphite*) adaptif.

**[Portofolio (rdhgstwn.vercel.app)](https://rdhgstwn.vercel.app/id/projects/it-quiz-apps)** · **[GitHub (@rdhgstwn)](https://github.com/rdhgstwn)**

---

## Pratinjau Aplikasi

| Beranda | Pengerjaan Kuis | Navigator Soal | Hasil & Pembahasan |
| :---: | :---: | :---: | :---: |
| ![Beranda](./docs/screenshots/home.png) | ![Pengerjaan Kuis](./docs/screenshots/quiz.png) | ![Navigator Soal](./docs/screenshots/navigator.png) | ![Hasil dan Pembahasan](./docs/screenshots/result.png) |

---

## Fitur Utama

- **20 Soal IT Terkurasi (Offline):** Disimpan terpisah dalam format JSON terstruktur ([assets/data/questions.json](./assets/data/questions.json)) dengan kategori, kunci jawaban berbasis ID (`optionId`), dan penjelasan singkat di setiap nomor.
- **Draf Otomatis & Perlindungan Progres:** Setiap jawaban langsung tersimpan lokal sehingga aman saat rotasi layar atau aplikasi ditutup mendadak. Tersedia kartu **Lanjutkan Draf** di beranda dan konfirmasi saat menekan tombol *Back* (`PopScope`).
- **Navigator 20 Soal & Validasi Kirim:** *Bottom sheet* daftar nomor memudahkan lompat antar soal. Jika masih ada soal kosong saat mengirim, dialog konfirmasi memberi pilihan melompat ke soal kosong pertama atau tetap mengirim.
- **Skor, Pembahasan, & Riwayat Lokal:** Menampilkan skor `0–100`, predikat (*Sangat Baik*, *Bagus*, *Perlu Latihan Lagi*), rincian benar/salah/kosong, ulasan pembahasan per soal, serta halaman **Riwayat Skor** yang dapat dibuka kembali kapan saja.
- **Tema Adaptif *Graphite Pro* & Responsif:** Mendukung **Sistem / Terang (`#FFFFFF` / `#F5F5F7`) / Gelap (`#0A0A0C` / `#161618`)** persisten dengan *semantic color tokens* Material 3 dan warna feedback solid (Deep Pine benar, Crimson salah, Amber draf), aman pada layar HP kecil (`360 dp`) hingga Tablet (`max-width 680 dp`), dan tahan pembesaran font sistem `1.5x`.

---

## Cakupan Materi (20 Soal)

| Kategori | Jumlah Soal |
| :--- | :---: |
| Sistem Operasi | 5 |
| Jaringan Komputer | 4 |
| Perangkat Keras | 2 |
| Pemrograman | 2 |
| Administrasi Server | 2 |
| Sejarah IT | 2 |
| Dasar Komputer | 1 |
| Perangkat Lunak | 1 |
| Basis Data | 1 |

---

## Tech Stack & Arsitektur

- **Framework:** Flutter `3.50+` & Dart `3` (`material_ui`)
- **State Management:** `flutter_riverpod` (`Notifier` & `AsyncNotifier`)
- **Navigasi:** `go_router`
- **Penyimpanan Lokal:** `shared_preferences`
- **Arsitektur:** *Feature-First Clean Architecture* (memisahkan layer `domain`, `data`, dan `presentation`)

```text
IT-Quiz-Apps/
├── assets/
│   ├── data/questions.json         # Bank 20 soal IT beserta pembahasan
│   └── images/logo.png             # Aset logo aplikasi
├── docs/
│   ├── PRD.md                      # Spesifikasi produk, alur layar, & kontrak domain
│   └── screenshots/                # Tangkapan layar aplikasi
├── lib/
│   ├── main.dart                   # Entry point & inisialisasi ProviderScope
│   ├── app/                        # Root MaterialApp.router & konfigurasi GoRouter
│   ├── core/                       # Semantic theme tokens (Light/Dark), spacing, formatter
│   ├── features/
│   │   ├── quiz/                   # domain (entities, scorer, repo) -> data -> presentation
│   │   ├── history/                # Halaman riwayat skor (Loading/Empty/Error/Data)
│   │   └── settings/               # Pengaturan tema persisten
│   └── shared/widgets/             # Komponen reusable (AppStateView, ResponsiveContainer)
└── test/                           # Unit tests & Widget tests
```

---

## Cara Menjalankan

### Prasyarat
- Flutter SDK `3.50+` & Dart `3.5+`
- Android SDK + JDK 17/21 (untuk build/emulator Android) atau Xcode (untuk target iOS)

### Instalasi & Jalankan
```bash
git clone https://github.com/rdhgstwn/IT-Quiz-Apps.git
cd IT-Quiz-Apps
flutter pub get
flutter run
```

### Build Android
```bash
# Debug APK
flutter build apk --debug

# Release App Bundle (Play Store)
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols/android
```

---

## Pengujian & Kualitas Kode

```bash
# Format kode Dart
dart format --output=none --set-exit-if-changed lib test

# Analisis statis (strict casts, inference, & lint rules)
flutter analyze

# Jalankan seluruh Unit Test & Widget Test
flutter test
```

Cakupan pengujian otomatis meliputi:
- **Unit Test (`QuizScorer`):** Perhitungan skor `0–100`, batas predikat (`80`/`60`), serta keamanan data kosong atau `optionId` tidak valid.
- **Asset Integrity Test:** Validasi struktur 20 soal, keunikan ID, kesesuaian `correctOptionId`, dan kelengkapan pembahasan pada `questions.json`.
- **Widget Test:** Alur pengerjaan kuis, dialog validasi soal kosong, *empty state* riwayat, Dark Mode, serta uji tata letak tanpa overflow pada ukuran `360×640` dengan *text scale* `1.5x`.

---

## Riwayat Versi

- **`main` (v1.0 — Flutter):** Implementasi lintas platform Android & iOS dengan Riverpod, GoRouter, draf lokal, pembahasan, riwayat skor, dan Dark Mode.
- **`legacy-java` (v0.x — Android Native Java/XML):** Versi awal proyek yang diarsipkan pada branch `legacy-java` (`git checkout legacy-java`).
