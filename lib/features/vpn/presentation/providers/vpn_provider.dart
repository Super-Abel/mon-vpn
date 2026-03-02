import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'dart:async';
import 'dart:math';
import '../../domain/entities/vpn_server.dart';
import '../../domain/repositories/vpn_repository.dart';
import '../../data/repositories/vpn_repository_provider.dart';

class VpnStateProvider extends ChangeNotifier {
  final Ref _ref;
  bool isConnected = false;
  int sessionSeconds = 0;
  double downloadSpeed = 0;
  double uploadSpeed = 0;
  double pingMs = 0;
  String selectedCountry = 'United States';
  String selectedFlag = 'US';
  List<VpnServer> servers = [];

  Timer? _sessionTimer;
  Timer? _dataTimer;
  final _random = Random();

  VpnStateProvider(this._ref) {
    _loadServers();
  }

  Future<void> _loadServers() async {
    final repository = _ref.read(vpnRepositoryProvider);
    servers = await repository.getServers();
    notifyListeners();
  }

  void toggleConnection() {
    if (isConnected) {
      disconnect();
    } else {
      connect(selectedCountry, selectedFlag);
    }
  }

  void connect(String country, String flag) {
    isConnected = true;
    selectedCountry = country;
    selectedFlag = flag;
    sessionSeconds = 0;

    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      sessionSeconds++;
      notifyListeners();
    });

    double currentDownload = 0;
    double currentUpload = 0;

    _dataTimer?.cancel();
    _dataTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      if (currentDownload < 36.5) {
        currentDownload += 2 + _random.nextDouble() * 3;
      } else {
        currentDownload = 30 + _random.nextDouble() * 12;
      }

      if (currentUpload < 36.5) {
        currentUpload += 1.5 + _random.nextDouble() * 2.5;
      } else {
        currentUpload = 25 + _random.nextDouble() * 12;
      }

      downloadSpeed = currentDownload;
      uploadSpeed = currentUpload;
      pingMs = 40 + _random.nextDouble() * 60;
      notifyListeners();
    });

    notifyListeners();
  }

  void disconnect() {
    isConnected = false;
    _sessionTimer?.cancel();
    _dataTimer?.cancel();
    downloadSpeed = 0;
    uploadSpeed = 0;
    sessionSeconds = 0;
    notifyListeners();
  }

  String get formattedTime {
    final h = (sessionSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((sessionSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (sessionSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _dataTimer?.cancel();
    super.dispose();
  }
}

// Global instance or use Riverpod
final vpnStateProvider = ChangeNotifierProvider((ref) => VpnStateProvider(ref));
