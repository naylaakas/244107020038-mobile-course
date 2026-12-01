|  | Pemrograman Mobile |
|--|--|
| **NIM** | 244107020038 |
| **Nama** | Nayla Akas Oktavia |
| **Kelas** | TI - 3H |

# WEEK 14
## Deployment & Monitoring

Praktikum ini melanjutkan pipeline CI dari Week 13 menuju persiapan kandidat rilis beta, distribusi internal, serta integrasi monitoring error dan analitik menggunakan **Firebase Crashlytics** dan **Firebase Analytics** pada aplikasi `campus_notify`.

---

## 1. Alur Rilis Beta & Monitoring

1. Pastikan commit kandidat lulus format, analisis statis, dan seluruh test.
2. Naikkan versi dan build number pada `pubspec.yaml` (`1.1.0+2` → `1.2.0+3`).
3. Bangun AAB release (`flutter build appbundle --release`) dari commit yang terverifikasi.
4. Distribusikan melalui track pengujian internal (Google Play Console **Internal testing**) atau alternatif privat (**Firebase App Distribution** / distribusi internal terbatas).
5. Pantau Crashlytics & Analytics untuk sinyal penggunaan dan error sebelum memperluas rilis.

---

## 2. Menyiapkan Kandidat Rilis (`1.2.0+3`)

### Versioning (`pubspec.yaml`)
```yaml
version: 1.2.0+3
```
- **1.2.0** = versi aplikasi (penambahan fitur telemetry & monitoring beta)
- **+3** = build number (dinaikkan dari `+2` pada Week 13)

### Pemeriksaan Lokal
```bash
cd 14-week-14-deployment-monitoring/campus_notify
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build appbundle --release
```

Hasil pemeriksaan lokal terbaru:
- `dart format --output=none --set-exit-if-changed .` → **37 files (0 changed)** ✅
- `flutter analyze --fatal-infos` → **No issues found!** ✅
- `flutter test` → **46/46 tests passed!** ✅

### Screenshot – Pemeriksaan Lokal

![Local Checks](screenshots/local-checks.png)

---

## 3. Distribusi Melalui Pengujian Internal

- **Play Console (Internal testing)**: Unggah `build/app/outputs/bundle/release/app-release.aab` ke track *Internal testing*, tambahkan daftar tester, dan bagikan tautan opt-in secara terbatas.
- **Alternatif distribusi privat**: Karena akses akun Google Play Console berbayar tidak tersedia, digunakan jalur alternatif distribusi privat (build internal / Firebase App Distribution) dan keterbatasannya dicatat di [`docs/release-report.md`](docs/release-report.md).

---

## 4. Integrasi Firebase Crashlytics & Analytics

Paket ditambahkan melalui:
```bash
flutter pub add firebase_crashlytics firebase_analytics
```

### Konfigurasi di `lib/core/telemetry_service.dart` & `lib/main.dart`

Setelah `Firebase.initializeApp()` selesai:
```dart
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
PlatformDispatcher.instance.onError = (error, stack) {
  FirebaseCrashlytics.instance.recordError(
    error,
    stack,
    fatal: true,
  );
  return true;
};
```

### Event Analytics Non-Sensitif

| Nama Event | Parameter | Arti / Tujuan |
|------------|-----------|---------------|
| `app_beta_opened` | `app_version: '1.2.0+3'` | Mengetahui build beta yang sedang aktif digunakan |
| `beta_feedback_sent` | `screen_name: '<nama_halaman>'` | Mengetahui halaman tempat tester mengirim umpan balik |

Seluruh parameter disaring oleh `TelemetryService.sanitizeParameters()` agar field sensitif (`email`, `token`, `password`, `secret`, `phone`, `user_id`, `content`) tidak pernah terkirim ke Analytics atau Crashlytics.

---

## 5. Tugas & Release Report

1. **Kandidat beta disiapkan**: versi `1.2.0+3` pada `pubspec.yaml` dengan pemeriksaan format, analyze, dan 46 unit/widget test lulus.
2. **Distribusi & keterbatasan**: didokumentasikan secara jujur pada [`docs/release-report.md`](docs/release-report.md).
3. **Crashlytics & Analytics**: dikonfigurasi pada `lib/core/telemetry_service.dart` dan `lib/main.dart`, serta diuji oleh `test/telemetry_service_test.dart`.
4. **Laporan rilis lengkap**: tersedia di [`docs/release-report.md`](docs/release-report.md).
5. **Penggunaan AI & penyamaran log**: didokumentasikan pada bagian akhir `docs/release-report.md`.

---

## 6. Refleksi

**1. Bukti apa yang diperlukan sebelum memperluas distribusi beta?**  
Hasil pemeriksaan CI yang hijau (format, `flutter analyze`, unit/widget test), catatan uji dari perangkat fisik (versi build, jenis perangkat/OS, langkah uji, hasil aktual), serta data monitoring awal dari Crashlytics (*crash-free users/sessions* stabil tanpa error fatal baru pada alur utama).

**2. Bagaimana Anda memutuskan untuk menahan atau melanjutkan rilis?**  
Rilis dilanjutkan jika alur utama berjalan normal, *crash-free rate* tinggi, dan tidak ada bug berdampak tinggi. Rilis ditahan (*hold/rollback*) apabila ditemukan crash berulang pada alur utama, error yang memengaruhi keamanan/izin aplikasi, atau masalah yang belum dapat direproduksi dan diperbaiki.

**3. Data apa yang tidak perlu dikirim ke layanan monitoring?**  
Data pribadi dan kredensial pengguna seperti alamat email, nomor telepon, token autentikasi/FCM, password, isi formulir pribadi, serta payload sensitif lainnya tidak boleh dikirim ke Firebase Analytics, Crashlytics, maupun AI.
