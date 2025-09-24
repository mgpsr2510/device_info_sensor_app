import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import '../providers/sensor_provider.dart';

class SensorInfoScreen extends StatefulWidget {
  const SensorInfoScreen({super.key});

  @override
  State<SensorInfoScreen> createState() => _SensorInfoScreenState();
}

class _SensorInfoScreenState extends State<SensorInfoScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensor Information'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer<SensorProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Flashlight Section
                _buildFlashlightSection(provider),
                const SizedBox(height: 20),
                // Gyroscope Section
                _buildGyroscopeSection(provider),
                if (provider.error != null) ...[
                  const SizedBox(height: 20),
                  _buildErrorWidget(provider.error!),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFlashlightSection(SensorProvider provider) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.flashlight_on,
                  color: provider.isFlashlightOn ? Colors.amber : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  'Flashlight Control',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Toggle the device flashlight on/off using native camera controls.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: provider.isLoading ? null : provider.toggleFlashlight,
                    icon: provider.isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            provider.isFlashlightOn ? Icons.flashlight_off : Icons.flashlight_on,
                          ),
                    label: Text(
                      provider.isFlashlightOn ? 'Turn Off' : 'Turn On',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: provider.isFlashlightOn ? Colors.amber : Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            if (provider.isFlashlightOn) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info, color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Flashlight is currently ON',
                      style: TextStyle(color: Colors.amber, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGyroscopeSection(SensorProvider provider) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.sensors,
                  color: provider.isGyroscopeActive ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  'Gyroscope Data',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Monitor device rotation and orientation using the gyroscope sensor.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: provider.isLoading
                        ? null
                        : (provider.isGyroscopeActive ? provider.stopGyroscope : provider.startGyroscope),
                    icon: provider.isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            provider.isGyroscopeActive ? Icons.stop : Icons.play_arrow,
                          ),
                    label: Text(
                      provider.isGyroscopeActive ? 'Stop Monitoring' : 'Start Monitoring',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: provider.isGyroscopeActive ? Colors.red : Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            if (provider.isGyroscopeActive) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info, color: Colors.green, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Gyroscope is active',
                          style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    if (provider.gyroscopeData != null) ...[
                      const SizedBox(height: 12),
                      _buildGyroscopeData(provider.gyroscopeData!),
                    ] else ...[
                      const SizedBox(height: 12),
                      _buildLoadingAnimation(),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGyroscopeData(GyroscopeData data) {
    return Column(
      children: [
        _buildDataRow('X-axis', data.x.toStringAsFixed(3), Colors.red),
        const SizedBox(height: 8),
        _buildDataRow('Y-axis', data.y.toStringAsFixed(3), Colors.green),
        const SizedBox(height: 8),
        _buildDataRow('Z-axis', data.z.toStringAsFixed(3), Colors.blue),
      ],
    );
  }

  Widget _buildDataRow(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'monospace',
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingAnimation() {
    return Container(
      height: 60,
      child: Lottie.asset(
        'assets/animations/sensor_loading.json',
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Card(
      color: Colors.red.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                error,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
