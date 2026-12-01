import 'package:campus_notify/core/telemetry_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TelemetryService', () {
    test(
      'sanitizeParameters menghapus key sensitif dan menjaga metadata aman',
      () {
        final result = TelemetryService.sanitizeParameters({
          'screen_name': 'home',
          'email': 'user@example.com',
          'token': 'secret-jwt-token',
          'password': '123',
          'app_version': '1.2.0+3',
        });

        expect(result, {'screen_name': 'home', 'app_version': '1.2.0+3'});
        expect(result.containsKey('email'), isFalse);
        expect(result.containsKey('token'), isFalse);
        expect(result.containsKey('password'), isFalse);
      },
    );

    test('logBetaFeedbackSent dan recordNonFatalTestError tidak throw tanpa Firebase', () async {
      await expectLater(
        TelemetryService.logBetaFeedbackSent(screenName: 'home'),
        completes,
      );
      await expectLater(TelemetryService.recordNonFatalTestError(), completes);
    });
  });
}
