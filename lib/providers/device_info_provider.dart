import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class DeviceInfo {
  final String deviceName;
  final String osVersion;
  final int batteryLevel;

  DeviceInfo({
    required this.deviceName,
    required this.osVersion,
    required this.batteryLevel,
  });
}

class DeviceInfoProvider with ChangeNotifier {
  static const MethodChannel _channel = MethodChannel('device_info_channel');
  
  DeviceInfo? _deviceInfo;
  bool _isLoading = false;
  String? _error;

  DeviceInfo? get deviceInfo => _deviceInfo;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchDeviceInfo() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final Map<dynamic, dynamic> result = await _channel.invokeMethod('getDeviceInfo');
      
      _deviceInfo = DeviceInfo(
        deviceName: result['deviceName'] ?? 'Unknown',
        osVersion: result['osVersion'] ?? 'Unknown',
        batteryLevel: result['batteryLevel'] ?? 0,
      );
    } catch (e) {
      _error = 'Failed to fetch device info: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
