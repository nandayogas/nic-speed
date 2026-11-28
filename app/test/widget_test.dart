import 'package:flutter_test/flutter_test.dart';
import 'package:nic_speed/main.dart';

void main() {
  testWidgets('Layar login menampilkan banner DEMO / SIMULATION MODE', (tester) async {
    await tester.pumpWidget(const NicSpeedApp());
    expect(find.textContaining('DEMO / SIMULATION MODE'), findsOneWidget);
  });
}
