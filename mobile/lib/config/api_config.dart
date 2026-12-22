/// The ONE place where the backend address is set.
///
/// - Android emulator: http://10.0.2.2:5000 (10.0.2.2 means "my computer" inside the emulator)
/// - Real phone on the same Wi-Fi: http://<your PC's Wi-Fi IP>:5000, e.g. http://192.168.1.5:5000
///
/// You can change it here, or without editing code:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.5:5000
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000',
  );

  static const String batchesPath = '/api/batches';

  /// How long to wait for the server before showing an error.
  static const Duration timeout = Duration(seconds: 10);
}
