/// Build-time settings, given with `--dart-define=API_URL=...`.
/// The default is the production API. For the development machine from the
/// Android emulator: `--dart-define=API_URL=http://10.0.2.2:8000`.
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://oya.jss-gn.com',
);

/// Address of the web site, used for the links that are shared.
const webUrl = String.fromEnvironment(
  'WEB_URL',
  defaultValue: 'http://10.0.2.2:3000',
);

/// Error monitoring is off when empty (`--dart-define=SENTRY_DSN=...`).
const sentryDsn = String.fromEnvironment('SENTRY_DSN');

/// A development server describes its files as being on "localhost", which on
/// a phone is the phone itself: those addresses are sent back to the API.
String mediaUrl(String url) {
  final uri = Uri.parse(url);
  if (uri.host != 'localhost' && uri.host != '127.0.0.1') return url;
  final api = Uri.parse(apiUrl);
  return uri
      .replace(scheme: api.scheme, host: api.host, port: api.port)
      .toString();
}
