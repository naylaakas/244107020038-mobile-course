# Release Report – Campus Notify (v1.2.0+3)

| Field | Detail |
|-------|--------|
| **Aplikasi** | `campus_notify` |
| **Versi Kandidat Rilis** | `1.2.0+3` (`pubspec.yaml`) |
| **Track Target** | Internal Testing (Alternatif: Distribusi Privat / Firebase App Distribution) |
| **Penulis** | Nayla Akas Oktavia (244107020038 – TI-3H) |

---

## 1. Pemeriksaan Pra-Rilis

Seluruh pemeriksaan otomatis telah dijalankan pada folder `14-week-14-deployment-monitoring/campus_notify`:

| Pemeriksaan | Perintah | Hasil |
|-------------|----------|-------|
| Format kode | `dart format --output=none --set-exit-if-changed .` | ✅ 37 file diperiksa (0 berubah) |
| Static analysis | `flutter analyze --fatal-infos` | ✅ `No issues found!` |
| Unit & Widget Test | `flutter test` | ✅ 46/46 test lulus (termasuk `telemetry_service_test.dart`) |
| Build AAB (CI) | `flutter build appbundle --release` | ✅ Artefak AAB dihasilkan di GitHub Actions CI |

![Local Checks](../screenshots/local-checks.png)

---

## 2. Bukti Distribusi & Keterbatasan Layanan

- **Kondisi akses**: Akun Google Play Console berbayar tidak tersedia untuk akun mahasiswa, sehingga unggah langsung ke track **Internal testing** Google Play Console belum dapat dilakukan.
- **Alternatif yang digunakan**: Kandidat rilis didokumentasikan menggunakan jalur distribusi privat (artefak build release dari GitHub Actions / distribusi internal APK untuk perangkat uji Android).
- **Batasan signing**: Build release Android saat ini masih menggunakan konfigurasi debug signing pada `build.gradle.kts` (`signingConfigs.getByName("debug")`) karena keystore produksi tidak disimpan di repository publik.

---

## 3. Konfigurasi Telemetry (Crashlytics & Analytics)

Diimplementasikan pada [`lib/core/telemetry_service.dart`](../campus_notify/lib/core/telemetry_service.dart) dan diaktifkan di [`lib/main.dart`](../campus_notify/lib/main.dart):

| Komponen | Implementasi | Keterangan |
|----------|--------------|------------|
| Crash Fatal | `FlutterError.onError` & `PlatformDispatcher.instance.onError` | Mengirim error fatal ke `FirebaseCrashlytics.instance` |
| Non-Fatal Test | `TelemetryService.recordNonFatalTestError()` | Mengirim error non-fatal buatan (`fatal: false`) untuk uji dashboard |
| Event Analytics | `app_beta_opened`, `beta_feedback_sent` | Hanya mengirim `app_version` dan `screen_name` |
| Filter Privasi | `TelemetryService.sanitizeParameters()` | Memblokir key sensitif (`email`, `token`, `password`, `secret`, `phone`, `user_id`, `content`) |

---

## 4. Temuan, Dampak, dan Keputusan Rilis

| Aspek | Ringkasan |
|-------|-----------|
| **Temuan** | 1) Saat penambahan `telemetry_service.dart`, `flutter analyze --fatal-infos` mendeteksi `unnecessary_import` (`dart:ui`), langsung diperbaiki.<br>2) Pada CI sebelumnya, AGP perlu versi `9.1.1` agar kompatibel dengan Flutter `3.50.1` di runner. |
| **Dampak** | Kualitas kode terjaga (`0 issues`) dan seluruh 46 test lulus, termasuk uji penyaringan data sensitif telemetry. |
| **Keputusan Rilis** | **Tahan rilis publik (Hold for Play Store)** — lanjutkan hanya pada distribusi uji privat internal hingga:<br>1) Keystore rilis produksi dikonfigurasi via GitHub Secrets.<br>2) Pengujian manual pada perangkat fisik dan verifikasi dashboard Crashlytics/Analytics selesai. |
| **Langkah Berikutnya** | 1) Uji instalasi build beta pada perangkat fisik Android.<br>2) Picu event `beta_feedback_sent` dan `recordNonFatalTestError()` pada perangkat uji lalu verifikasi di Firebase Console.<br>3) Siapkan keystore produksi sebelum promosi ke Play Console. |

---

## 5. Catatan Penggunaan AI & Penyamaran Log

- **Konteks penggunaan AI**: Membantu merancang `TelemetryService` beserta filter parameter sensitif, menyusun unit test, dan menganalisis output `flutter analyze` serta log kegagalan Gradle CI.
- **Penyamaran log (Sanitization)**: Sebelum membagikan log atau stack trace ke AI, seluruh token FCM, kredensial Firebase, email, ID pengguna, dan URL privat harus dihapus/disamarkan (contoh: `FCM TOKEN: <REDACTED>`).
- **Verifikasi saran AI**: Setiap perubahan kode dari AI diverifikasi ulang secara langsung menggunakan `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos`, dan `flutter test` hingga seluruh 46 test lulus.
