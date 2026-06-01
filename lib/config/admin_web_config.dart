/// URL panel admin website (Firebase Hosting).
///
/// Untuk development lokal, jalankan:
/// `firebase emulators:start --only hosting`
/// lalu build/run dengan:
/// `--dart-define=ADMIN_WEB_URL=http://localhost:5000`
class AdminWebConfig {
  static const String url = String.fromEnvironment(
    'ADMIN_WEB_URL',
    defaultValue: 'https://pas-x-7f799.web.app',
  );
}
