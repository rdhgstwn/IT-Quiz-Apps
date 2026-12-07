# PRD — IT Quiz (v1.0 Flutter Rebuild)

Dokumen ini menjadi kontrak **Tahap 1** (`mobile-app-blueprint`) untuk membangun ulang proyek legacy `IT-Quiz-Apps` (Android Java/XML) menjadi aplikasi cross-platform **Android & iOS** menggunakan **Flutter + Riverpod + GoRouter**, sekaligus melatih pola arsitektur untuk **EduSmart Mobile**.

---

## 1. Masalah & Tujuan
- **Masalah pada versi lama (Java/XML):**
  - Aplikasi crash (`NullPointerException`) jika ada satu soal saja yang tidak dijawab.
  - Tampilan Dark Mode rusak (teks terang di atas kartu terang, ActionBar muncul tidak konsisten).
  - 20 soal di-hardcode di 1.063 baris XML dengan penilaian berbasis pencocokan string mentah yang rentan typo.
  - Jawaban hilang saat rotasi layar, back stack menumpuk, dan hanya mendukung Android.
- **Tujuan v1.0:**
  - Membangun ulang aplikasi kuis IT yang rapi, tahan crash, mendukung **Android & iOS**, lengkap dengan **Light/Dark Mode**, penyimpanan draf lokal, pembahasan jawaban, riwayat skor, serta pengujian otomatis (Unit + Widget Test).
- **Pengguna Target:** Pelajar/mahasiswa IT & pengguna umum (single-role offline learner).
- **Platform Target:** Android (`minSdk 24+`) & iOS (`iOS 15+`), mendukung HP kecil (`360 dp`), HP standar (`390+ dp`), dan Tablet/Landscape (`≥ 600 dp`).

---

## 2. Batas Scope (MVP v1.0 vs Later)

### Wajib di MVP (v1.0)
1. **Beranda (`HomeScreen`):** Identitas aplikasi (`logo.png`), ringkasan paket kuis (20 soal), kartu **Lanjutkan Draf** jika ada sesi belum selesai, tombol **Mulai Kuis**, akses **Riwayat Skor**, dan pengalih tema (Sistem / Terang / Gelap).
2. **Pengerjaan Kuis (`QuizScreen`):**
   - 20 soal IT terstruktur (`questionId`, `optionId`, kategori, penjelasan) dengan seluruh typo & kunci jawaban diperbaiki (termasuk Soal 1 → `Sistem komputer`, Soal 5 → `Charles Babbage`, Soal 9 → `Hard disk`, Soal 15 → `Multitasking`, Soal 18 → `Squid`).
   - Navigasi per soal + lembar daftar nomor soal (menandai soal terjawab vs belum terjawab).
   - Validasi aman saat kirim jawaban: jika ada soal belum dijawab, tampilkan dialog jelas (lompat ke soal kosong pertama atau kirim apa adanya — nol crash).
   - Auto-simpan draf jawaban lokal (tahan rotasi layar dan penutupan aplikasi) + konfirmasi tombol Back (`PopScope`).
3. **Hasil & Pembahasan (`ResultScreen`):**
   - Skor total (`0–100`), ringkasan benar/salah/kosong, predikat (*Sangat Baik* ≥ 80, *Baik* ≥ 60, *Perlu Latihan Lagi* < 60).
   - Daftar pembahasan per soal (pilihan pengguna, kunci jawaban benar, penjelasan singkat).
   - Navigasi bersih: **Ulangi Kuis** dan **Kembali ke Beranda** (tanpa menumpuk stack).
4. **Riwayat Skor (`HistoryScreen`):**
   - Daftar percobaan tersimpan lokal lengkap dengan 4 state UI (`Loading`, `Empty + CTA`, `Error + Coba Lagi`, `Populated`) serta opsi hapus riwayat.

### Ditunda ke v1.1+ (Out of Scope MVP)
- Login akun & sinkronisasi ke backend Laravel Sanctum EduSmart (disiapkan arsitekturnya melalui kontrak `QuizRepository`).
- Mode ujian berbatas waktu (*countdown timer*) & filter per kategori.

---

## 3. Screen Map & Alur Navigasi (`GoRouter`)

```text
/ (HomeScreen)
 ├── /quiz (QuizScreen — mulai baru atau lanjutkan draf)
 │    └── [Submit] -> replace -> /result (ResultScreen — skor + pembahasan)
 │         ├── [Ulangi Kuis] -> replace -> /quiz
 │         └── [Beranda] -> go -> /
 └── /history (HistoryScreen — riwayat percobaan + 4-state view)
      └── [Tap Riwayat] -> /result (detail hasil tersimpan)
```

---

## 4. Offline Matrix

| Fitur | Mode Offline | Perilaku |
|---|---|---|
| Bank 20 Soal IT | Penuh (bundled local data) | Langsung tersedia tanpa internet |
| Draf Jawaban Kuis | Penuh (local storage) | Auto-save tiap pilihan; aman saat rotasi/restart |
| Perhitungan Skor & Pembahasan | Penuh (`QuizScorer` domain) | Evaluasi instan dengan `optionId` bertipe |
| Riwayat Skor | Penuh (local storage) | Persisten lintas sesi |
| Pengaturan Tema | Penuh (local storage) | Mengingat pilihan Sistem/Terang/Gelap |

---

## 5. Permission Matrix

| Izin Perangkat | Status | Catatan |
|---|---|---|
| Internet / Kamera / Lokasi / Storage Eksternal | **Tidak diperlukan di v1.0** | Zero-permission app — langsung ramah privasi dan review Play Store / App Store |

---

## 6. Kontrak Domain (*Single Source of Truth*)

- **Entitas Utama (`features/quiz/domain/`):**
  - `QuizOption(id, label)`
  - `QuizQuestion(id, number, category, prompt, options, correctOptionId, explanation)`
  - `QuizAttemptResult(id, completedAt, totalQuestions, correctCount, wrongCount, unansweredCount, score, grade, selectedAnswers)`
  - `QuizGrade` enum: `excellent` (`≥ 80`), `good` (`≥ 60`), `needsPractice` (`< 60`)
- **Domain Calculator (`QuizScorer`):**
  - Rumus baku: $\text{score} = \text{round}\left(\frac{\text{correctCount}}{\text{totalQuestions}} \times 100\right)$ (untuk 20 soal = 5 poin per jawaban benar, rentang `0..100`).
  - Cocokkan eksklusif menggunakan `optionId == question.correctOptionId` (bukan perbandingan teks).
- **Kriteria Keberhasilan (DoD):**
  - `dart format`, `flutter analyze`, `flutter test`, dan `audit_mobile_project.sh` lulus 100%.
  - Terverifikasi visual di emulator pada Light Mode, Dark Mode, rotasi layar, dan text scale besar.
