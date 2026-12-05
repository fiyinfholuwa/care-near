/// Central runtime configuration.
///
/// Switch between demo data and the real backend at build time:
///
/// ```bash
/// # demo data (default)
/// flutter run
///
/// # real backend
/// flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.carenear.ng
/// ```
///
/// Nothing else in the app needs to change: [AppDependencies] reads [useMockData]
/// and wires either the mock or the HTTP repositories behind the same interfaces.
class AppConfig {
  AppConfig._();

  /// When true every repository is served from in-memory demo data.
  static const bool useMockData = bool.fromEnvironment('USE_MOCK', defaultValue: true);

  /// Backend origin, without the `/api/v1` suffix.
  static const String apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'https://api.carenear.ng');

  /// API version prefix (PRD §7.3: all APIs are versioned beginning with /api/v1).
  static const String apiPrefix = '/api/v1';

  /// Simulated latency applied to mock calls so loading states are visible.
  static const Duration mockLatency = Duration(milliseconds: 450);

  /// Network timeout for real API calls.
  static const Duration requestTimeout = Duration(seconds: 20);

  /// Demo shortcuts (mock mode only): `--dart-define=DEMO_ROLE=patient|doctor`
  /// signs in automatically; `--dart-define=DEMO_ROUTE=/nearby` opens a screen.
  static const String demoRole = String.fromEnvironment('DEMO_ROLE');
  static const String demoRoute = String.fromEnvironment('DEMO_ROUTE');

  static const String appName = 'CareNear';
  static const String currency = '₦';
  static const String emergencyNumber = '112';
  static const String supportWhatsApp = '+2348000000000';

  /// Business rules that the admin can configure server-side; mirrored here
  /// for the demo build.
  static const double platformCommissionRate = 0.15;
  static const int requestAcceptSeconds = 60;
  static const int reconnectWindowSeconds = 30;
  static const int followUpWindowHours = 72;
  static const List<int> radiusChipsMinutes = [5, 10, 15, 30];
  static const int minNearbyResultsBeforeExpand = 3;

  /// OpenStreetMap tiles are used for the map so no API key is required.
  static const String mapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String mapUserAgent = 'com.carenear.carenear';
}
