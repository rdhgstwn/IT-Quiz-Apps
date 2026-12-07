# IT Quiz (Flutter — Android & iOS)

Aplikasi kuis pengetahuan dasar Teknologi Informasi (20 soal pilihan ganda) lintas platform **Android & iOS**, dibangun ulang menggunakan **Flutter + Riverpod + GoRouter** mengikuti playbook [mobile-app-blueprint](https://github.com/rdhgstwn/mobile-app-blueprint).

> **Arsip Versi Lama:** Kode proyek awal berbasis Android Native (Java + XML) tetap tersimpan utuh di branch `legacy-java` (`git checkout legacy-java`).

---

## Fitur Utama (v1.0)

- **20 Soal IT Terstruktur & Terkurasi:** Disimpan terpisah di [assets/data/questions.json](./assets/data/questions.json) dengan ID bertipe (`questionId` & `optionId`), kategori, dan pembahasan per soal — seluruh typo dan kunci jawaban versi lama telah diperbaiki.
- **Anti-Crash & Validasi Jawaban:** Tidak lagi *force close* ketika ada soal kosong. Saat menekan **Kirim Jawaban** dengan soal tersisa, dialog konfirmasi memberi pilihan melompat langsung ke soal kosong pertama atau tetap mengirim.
- **Draf Otomatis Lokal (Offline-First):** Setiap pilihan langsung tersimpan ke penyimpanan lokal sehingga aman saat layar diputar atau aplikasi ditutup mendadak, lengkap dengan kartu **Lanjutkan Draf** di beranda dan konfirmasi tombol Back (`PopScope`).
- **Navigator 20 Soal:** *Bottom sheet* daftar nomor soal untuk memantau progres terjawab dan berpindah cepat ke soal mana pun.
- **Hasil, Pembahasan, & Riwayat Skor:** Menampilkan skor `0–100`, predikat (*Sangat Baik*, *Bagus*, *Perlu Latihan Lagi*), ringkasan benar/salah/kosong, ulasan tiap soal beserta penjelasannya, serta halaman **Riwayat Skor** dengan 4 kontrak state (`Loading`, `Empty`, `Error`, `Populated`).
- **Light & Dark Mode Adaptif:** Semantic theme tokens Material 3 dengan pilihan *Sistem / Terang / Gelap* persisten, layout responsif HP kecil (`360dp`) hingga Tablet (`680dp` max-width), dan lolos uji *text scaling* `1.5x`.

---

## Tech Stack & Arsitektur

- **Framework:** Flutter `3.50+` / Dart `3` (`package:material_ui/material_ui.dart`)
- **State Management:** `flutter_riverpod` (`Notifier` & `AsyncNotifier`)
- **Navigasi:** `go_router`
- **Persistensi Lokal:** `shared_preferences` (draf kuis, riwayat skor, preferensi tema)
- **Linting & Testing:** `flutter_lints` ketat (`strict-casts`, `strict-inference`, `avoid_print`) + Unit & Widget Tests

### Struktur Folder (*Feature-First Clean Architecture*)

```text
IT-Quiz-Apps/
├── docs/
│   └── PRD.md                        # Mini-PRD v1.0, Screen Map, Offline Matrix, & Domain Contract
├── assets/
│   ├── data/questions.json           # Bank 20 soal IT terstruktur + pembahasan
│   └── images/logo.png               # Aset logo aplikasi
├── lib/
│   ├── main.dart                     # Entry point & bootstrap ProviderScope
│   ├── app/
│   │   ├── app.dart                  # Root MaterialApp.router (Light/Dark theme)
│   │   └── router/app_router.dart    # Route table (/, /quiz, /result, /history)
│   ├── core/
│   │   ├── theme/                    # Semantic color tokens, spacing, & AppTheme
│   │   └── utils/                    # Formatter tanggal lokal
│   ├── features/
│   │   ├── quiz/                     # domain (entities, scorer, repo) -> data -> presentation
│   │   ├── history/                  # Riwayat percobaan kuis (4-state UI)
│   │   └── settings/                 # Pengaturan tema persisten
│   └── shared/widgets/               # Komponen reusable (AppStateView, ResponsiveContainer)
├── test/                             # Unit tests (QuizScorer, JSON integrity) & Widget tests
└── .vscode/                          # Rekomendasi ekstensi Open VSX, format-on-save, & launch profile
```

---

## Cara Menjalankan

### Prasyarat
- Flutter SDK `3.50+` & Dart `3.5+`
- Android SDK + JDK 17/21 (untuk target Android) atau Xcode/CI macOS (untuk target iOS)

### Instalasi & Jalankan
```bash
# 1. Pasang dependensi
flutter pub get

# 2. Jalankan di emulator atau perangkat terhubung
flutter run

# Atau pilih perangkat spesifik
flutter devices
flutter run -d emulator-5554
```

### Build APK
```bash
# Debug APK
flutter build apk --debug

# Release App Bundle (dengan obfuscation)
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols/android
```

---

## Verifikasi Kualitas (*Definition of Done*)

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Seluruh pengujian mencakup:
- **Unit Test (`QuizScorer`):** Skor penuh `100`, batas predikat (`80`/`60`), dan keamanan soal kosong / `optionId` tidak valid.
- **Asset Integrity Test:** Memastikan `questions.json` selalu berisi 20 soal valid, kunci jawaban cocok dengan opsi, dan bebas typo lama.
- **Widget Test:** Alur kuis end-to-end, dialog validasi soal kosong, *empty state* riwayat, Dark Mode, serta uji tanpa overflow pada layar `360×640` dengan *text scale* `1.5x`.
