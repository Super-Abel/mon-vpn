import '../entities/vpn_server.dart';

abstract class VpnRepository {
  Future<List<VpnServer>> getServers();
}
