import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class VpnService extends ChangeNotifier {
  static const _channel = MethodChannel('com.netguard.app/vpn');

  bool _isRunning = false;
  int _blocked = 0;
  int _allowed = 0;

  bool get isRunning => _isRunning;
  int get blocked => _blocked;
  int get allowed => _allowed;

  Future<void> start() async {
    try {
      final result = await _channel.invokeMethod<bool>('startVpn');
      if (result == true) {
        _isRunning = true;
        notifyListeners();
      }
    } on PlatformException catch (e) {
      debugPrint('Failed to start VPN: ${e.message}');
    }
  }

  Future<void> stop() async {
    try {
      final result = await _channel.invokeMethod<bool>('stopVpn');
      if (result == true) {
        _isRunning = false;
        _blocked = 0;
        _allowed = 0;
        notifyListeners();
      }
    } on PlatformException catch (e) {
      debugPrint('Failed to stop VPN: ${e.message}');
    }
  }

  Future<void> refreshStats() async {
    try {
      final result = await _channel.invokeMethod<Map>('getStats');
      if (result != null) {
        _blocked = result['blocked'] as int? ?? 0;
        _allowed = result['allowed'] as int? ?? 0;
        notifyListeners();
      }
    } on PlatformException catch (e) {
      debugPrint('Failed to get stats: ${e.message}');
    }
  }

  Future<void> clearStats() async {
    try {
      await _channel.invokeMethod('clearStats');
      _blocked = 0;
      _allowed = 0;
      notifyListeners();
    } on PlatformException catch (e) {
      debugPrint('Failed to clear stats: ${e.message}');
    }
  }

  Future<void> updateBlocklist(List<String> domains) async {
    try {
      await _channel.invokeMethod('updateBlocklist', {'domains': domains});
    } on PlatformException catch (e) {
      debugPrint('Failed to update blocklist: ${e.message}');
    }
  }
}
