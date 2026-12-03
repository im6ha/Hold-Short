/// Configuration for the whole app (dummy-data behaviour, simulated services).
class AppConfig {
  AppConfig._();

  /// Simulated latency of the local "repositories".
  static const Duration simulatedLatency = Duration(milliseconds: 600);

  /// Simulated duration of the (fake) Google Play purchase flow.
  static const Duration purchaseLatency = Duration(milliseconds: 1400);

  /// The incident promoted on Home and in the Incident Library.
  static const String featuredIncidentId = 'ac143';

  /// Dummy price returned by the simulated billing service.
  static const String proPrice = r'$4.99';

  static const String contactEmail = 'feedback@holdshort.app';
}
