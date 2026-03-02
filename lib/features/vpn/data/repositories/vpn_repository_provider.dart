import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/vpn_repository.dart';
import 'vpn_repository_impl.dart';

final vpnRepositoryProvider = Provider<VpnRepository>((ref) {
  return VpnRepositoryImpl();
});
