import '../../domain/entities/vpn_server.dart';
import '../../domain/repositories/vpn_repository.dart';

class VpnRepositoryImpl implements VpnRepository {
  @override
  Future<List<VpnServer>> getServers() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockServers;
  }

  final List<VpnServer> _mockServers = [
    const VpnServer(
      id: "us-1",
      country: "United States",
      flagCode: "US",
      latency: 165,
      locationCount: 44,
      isRecommended: true,
    ),
    const VpnServer(
      id: "cm-1",
      country: "Cameroon",
      flagCode: "CM",
      latency: 85,
      locationCount: 12,
      isRecommended: true,
    ),
    const VpnServer(
      id: "fr-1",
      country: "France",
      flagCode: "FR",
      latency: 210,
      locationCount: 25,
    ),
    const VpnServer(
      id: "de-1",
      country: "Germany",
      flagCode: "DE",
      latency: 543,
      locationCount: 44,
    ),
    const VpnServer(
      id: "uk-1",
      country: "United Kingdom",
      flagCode: "GB",
      latency: 543,
      locationCount: 18,
    ),
    const VpnServer(
      id: "au-1",
      country: "Australia",
      flagCode: "AU",
      latency: 543,
      locationCount: 46,
    ),
    const VpnServer(
      id: "ca-1",
      country: "Canada",
      flagCode: "CA",
      latency: 190,
      locationCount: 30,
    ),
    const VpnServer(
      id: "jp-1",
      country: "Japan",
      flagCode: "JP",
      latency: 320,
      locationCount: 15,
    ),
  ];
}
