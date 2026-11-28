import 'package:flutter_test/flutter_test.dart';
import 'package:nic_speed/main.dart';

void main() {
  testWidgets('Banner DEMO / SIMULATION MODE tampil saat aplikasi dibuka', (tester) async {
    await tester.pumpWidget(const NicSpeedApp());
    expect(find.textContaining('DEMO / SIMULATION MODE'), findsOneWidget);
  });
}
