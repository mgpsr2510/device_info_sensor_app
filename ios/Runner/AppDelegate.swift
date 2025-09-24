import UIKit
import Flutter
import AVFoundation

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    
    // Device Info Channel
    let deviceInfoChannel = FlutterMethodChannel(name: "device_info_channel",
                                                binaryMessenger: controller.binaryMessenger)
    deviceInfoChannel.setMethodCallHandler({
      (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      if call.method == "getDeviceInfo" {
        self.getDeviceInfo(result: result)
      } else {
        result(FlutterMethodNotImplemented)
      }
    })
    
    // Sensor Channel
    let sensorChannel = FlutterMethodChannel(name: "sensor_channel",
                                           binaryMessenger: controller.binaryMessenger)
    sensorChannel.setMethodCallHandler({
      (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "toggleFlashlight":
        self.toggleFlashlight(result: result)
      case "startGyroscope":
        self.startGyroscope(result: result)
      case "stopGyroscope":
        self.stopGyroscope(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    })
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  private func getDeviceInfo(result: FlutterResult) {
    let device = UIDevice.current
    let batteryLevel = Int(device.batteryLevel * 100)
    
    let deviceInfo: [String: Any] = [
      "deviceName": device.name,
      "osVersion": "iOS \(device.systemVersion)",
      "batteryLevel": batteryLevel
    ]
    
    result(deviceInfo)
  }
  
  private func toggleFlashlight(result: FlutterResult) {
    guard let device = AVCaptureDevice.default(for: .video), device.hasTorch else {
      result(false)
      return
    }
    
    do {
      try device.lockForConfiguration()
      device.torchMode = device.torchMode == .on ? .off : .on
      device.unlockForConfiguration()
      result(device.torchMode == .on)
    } catch {
      result(false)
    }
  }
  
  private func startGyroscope(result: FlutterResult) {
    // iOS gyroscope implementation would require Core Motion framework
    // For now, just return success
    result(true)
  }
  
  private func stopGyroscope(result: FlutterResult) {
    // iOS gyroscope implementation would require Core Motion framework
    // For now, just return success
    result(true)
  }
}
