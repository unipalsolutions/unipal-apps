/// API base URL, set per build: `flutter run --dart-define=UNIPAL_API_URL=http://localhost:8000`.
/// Release builds for staging pass the staging API.
const apiUrl = String.fromEnvironment('UNIPAL_API_URL', defaultValue: 'https://api.unipal.group');

/// The company the app works in (its sales team), like HUB_COMPANY on the hub.
const companySlug = String.fromEnvironment('UNIPAL_COMPANY', defaultValue: 'tax');
