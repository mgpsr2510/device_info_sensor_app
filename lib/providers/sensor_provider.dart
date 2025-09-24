import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class GyroscopeData {
  final double x;
  final double y;
  final double z;

  GyroscopeData({
    required this.x,
    required this.y,
    required this.z,
  });
}

class SensorProvider with ChangeNotifier {
  static const MethodChannel _channel = MethodChannel('sensor_channel');
  
  bool _isFlashlightOn = false;
  bool _isGyroscopeActive = false;
  GyroscopeData? _gyroscopeData;
  bool _isLoading = false;
  String? _error;

  bool get isFlashlightOn => _isFlashlightOn;
  bool get isGyroscopeActive => _isGyroscopeActive;
  GyroscopeData? get gyroscopeData => _gyroscopeData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> toggleFlashlight() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final bool result = await _channel.invokeMethod('toggleFlashlight');
      _isFlashlightOn = result;
    } catch (e) {
      _error = 'Failed to toggle flashlight: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startGyroscope() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _channel.invokeMethod('startGyroscope');
      _isGyroscopeActive = true;
    } catch (e) {
      _error = 'Failed to start gyroscope: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> stopGyroscope() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _channel.invokeMethod('stopGyroscope');
      _isGyroscopeActive = false;
      _gyroscopeData = null;
    } catch (e) {
      _error = 'Failed to stop gyroscope: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateGyroscopeData(double x, double y, double z) {
    _gyroscopeData = GyroscopeData(x: x, y: y, z: z);
    notifyListeners();
  }
}
