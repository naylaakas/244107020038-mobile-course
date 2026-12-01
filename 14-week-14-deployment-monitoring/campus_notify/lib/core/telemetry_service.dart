import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Layanan telemetry (Crashlytics & Analytics) untuk monitoring rilis beta.
///
/// Hanya mencatat event dan metadata non-sensitif (tanpa email, token,
/// password, atau isi formulir pengguna).
class TelemetryService {
  static const Set<String> _blockedKeys = {
    'email',
    'token',
    'password',
    'secret',
    'phone',
    'user_id',
    'content',
  };

  /// Mengaktifkan handler error fatal Flutter dan PlatformDispatcher
  /// ke Firebase Crashlytics setelah [Firebase.initializeApp] berhasil.
  static void initCrashlytics() {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// Menyaring parameter agar tidak ada field sensitif (PII/kredensial)
  /// yang terkirim ke Firebase Analytics.
  static Map<String, Object> sanitizeParameters(
    Map<String, Object>? parameters,
  ) {
    if (parameters == null || parameters.isEmpty) {
      return const {};
    }
    final sanitized = <String, Object>{};
    for (final entry in parameters.entries) {
      if (!_blockedKeys.contains(entry.key.toLowerCase())) {
        sanitized[entry.key] = entry.value;
      }
    }
    return sanitized;
  }

  /// Mencatat event Analytics non-sensitif.
  static Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    try {
      final safeParams = sanitizeParameters(parameters);
      await FirebaseAnalytics.instance.logEvent(
        name: name,
        parameters: safeParams.isEmpty ? null : safeParams,
      );
    } catch (e) {
      debugPrint('Telemetry logEvent skipped: $e');
    }
  }

  /// Contoh event non-sensitif sesuai panduan rilis beta.
  static Future<void> logBetaFeedbackSent({required String screenName}) {
    return logEvent(
      name: 'beta_feedback_sent',
      parameters: {'screen_name': screenName},
    );
  }

  /// Mengirim satu error non-fatal buatan untuk verifikasi dashboard Crashlytics.
  static Future<void> recordNonFatalTestError() async {
    try {
      await FirebaseCrashlytics.instance.recordError(
        StateError('Simulated non-fatal telemetry check (v1.2.0+3)'),
        StackTrace.current,
        reason: 'Week 14 telemetry verification',
        fatal: false,
      );
    } catch (e) {
      debugPrint('Telemetry recordError skipped: $e');
    }
  }
}
