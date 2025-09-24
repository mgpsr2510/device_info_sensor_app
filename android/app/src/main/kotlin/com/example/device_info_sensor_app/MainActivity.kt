package com.example.device_info_sensor_app

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.camera2.CameraAccessException
import android.hardware.camera2.CameraManager
import android.os.BatteryManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val DEVICE_INFO_CHANNEL = "device_info_channel"
    private val SENSOR_CHANNEL = "sensor_channel"
    
    private lateinit var cameraManager: CameraManager
    private lateinit var sensorManager: SensorManager
    private var gyroscopeSensor: Sensor? = null
    private var gyroscopeListener: SensorEventListener? = null
    private var isFlashlightOn = false
    private var cameraId: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        cameraManager = getSystemService(Context.CAMERA_SERVICE) as CameraManager
        sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
        gyroscopeSensor = sensorManager.getDefaultSensor(Sensor.TYPE_GYROSCOPE)
        
        // Get camera ID for flashlight
        try {
            cameraId = cameraManager.cameraIdList[0]
        } catch (e: CameraAccessException) {
            e.printStackTrace()
        }

        // Device Info Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_INFO_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getDeviceInfo" -> {
                    try {
                        val deviceInfo = getDeviceInfo()
                        result.success(deviceInfo)
                    } catch (e: Exception) {
                        result.error("DEVICE_INFO_ERROR", "Failed to get device info", e.message)
                    }
                }
                else -> result.notImplemented()
            }
        }

        // Sensor Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SENSOR_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "toggleFlashlight" -> {
                    try {
                        val isOn = toggleFlashlight()
                        result.success(isOn)
                    } catch (e: Exception) {
                        result.error("FLASHLIGHT_ERROR", "Failed to toggle flashlight", e.message)
                    }
                }
                "startGyroscope" -> {
                    try {
                        startGyroscope()
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("GYROSCOPE_ERROR", "Failed to start gyroscope", e.message)
                    }
                }
                "stopGyroscope" -> {
                    try {
                        stopGyroscope()
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("GYROSCOPE_ERROR", "Failed to stop gyroscope", e.message)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun getDeviceInfo(): Map<String, Any> {
        val batteryManager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val batteryLevel = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
        
        return mapOf(
            "deviceName" to Build.MODEL,
            "osVersion" to "Android ${Build.VERSION.RELEASE}",
            "batteryLevel" to batteryLevel
        )
    }

    private fun toggleFlashlight(): Boolean {
        return try {
            if (cameraId != null) {
                cameraManager.setTorchMode(cameraId!!, !isFlashlightOn)
                isFlashlightOn = !isFlashlightOn
                isFlashlightOn
            } else {
                false
            }
        } catch (e: CameraAccessException) {
            e.printStackTrace()
            false
        }
    }

    private fun startGyroscope() {
        gyroscopeListener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent?) {
                event?.let {
                    if (it.sensor.type == Sensor.TYPE_GYROSCOPE) {
                        // Send gyroscope data back to Flutter
                        // This would require a different approach to send continuous data
                        // For now, we'll just log it
                        android.util.Log.d("Gyroscope", "X: ${it.values[0]}, Y: ${it.values[1]}, Z: ${it.values[2]}")
                    }
                }
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
                // Handle accuracy changes if needed
            }
        }

        gyroscopeSensor?.let { sensor ->
            sensorManager.registerListener(gyroscopeListener, sensor, SensorManager.SENSOR_DELAY_NORMAL)
        }
    }

    private fun stopGyroscope() {
        gyroscopeListener?.let { listener ->
            sensorManager.unregisterListener(listener)
            gyroscopeListener = null
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        stopGyroscope()
    }
}
