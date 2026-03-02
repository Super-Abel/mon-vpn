class VpnServer {
  final String id;
  final String country;
  final String flagCode; // e.g. 'US', 'GB'
  final int latency;
  final int locationCount;
  final bool isConnected;
  final bool isRecommended;

  const VpnServer({
    required this.id,
    required this.country,
    required this.flagCode,
    required this.latency,
    this.locationCount = 1,
    this.isConnected = false,
    this.isRecommended = false,
  });
}
