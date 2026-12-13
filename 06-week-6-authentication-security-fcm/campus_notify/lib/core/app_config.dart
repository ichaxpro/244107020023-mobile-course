/// Build-time configuration. These values are compiled into the app, so they
/// are configuration, not secrets. Never put private keys here.
///
/// flutter build apk --release --dart-define=API_BASE_URL=https://api.example.ac.id
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://example-campus-api.test',
);
