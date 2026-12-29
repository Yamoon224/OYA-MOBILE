/// Build-time settings, given with `--dart-define=API_URL=...`.
/// The default targets the development machine from the Android emulator.
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8000',
);

/// Error monitoring is off when empty (`--dart-define=SENTRY_DSN=...`).
const sentryDsn = String.fromEnvironment('SENTRY_DSN');
