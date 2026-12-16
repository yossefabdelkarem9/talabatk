import 'package:flutter_test/flutter_test.dart';
import '../scripts/seed_firestore.dart' as seed;

void main() {
  testWidgets('Run seed', (tester) async {
    seed.main();
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });
}
