import 'dart:math' as math;
import '../api/api_client.dart';

/// Data contoh untuk Demo Mode. Dibuat di aplikasi, tidak dikirim ke controller,
/// dan selalu diberi label DEMO di layar.
class DemoTelemetry {
  static Map<String, dynamic> sample() {
    final now = DateTime.now();
    final t = now.millisecondsSinceEpoch / 1000;
    final noise = (math.Random().nextDouble() - 0.5) * 40;
    return {
      'source': 'DEMO',
      'timestamp': now.toUtc().toIso8601String(),
      'rpm': (3000 + 2000 * math.sin(t / 4) + noise).round(),
      'voltageV': double.parse((12.6 + 0.3 * math.sin(t / 7)).toStringAsFixed(2)),
      'temperatureC': double.parse((78 + 4 * math.sin(t / 15)).toStringAsFixed(1)),
    };
  }
}

/// Ambil data dari server jika sudah masuk. Jika tidak, atau server gagal, pakai data DEMO.
Future<Map<String, dynamic>> readTelemetry(ApiClient api) async {
  if (api.isLoggedIn) {
    try {
      return await api.telemetry();
    } catch (_) {
      // Server tidak terjangkau: lanjut ke data DEMO.
    }
  }
  return DemoTelemetry.sample();
}
