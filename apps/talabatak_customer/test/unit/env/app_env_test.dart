import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/core/env/app_env.dart';

void main() {
  test('development defaults to local Firebase emulators without telemetry', () {
    expect(AppEnv.firebaseMode, 'emulator');
    expect(AppEnv.useFirebaseEmulators, isTrue);
    expect(AppEnv.enableAnalytics, isFalse);
    expect(AppEnv.enableCrashlytics, isFalse);
  });
}
