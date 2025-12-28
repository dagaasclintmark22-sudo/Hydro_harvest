import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hydro_harvest/screens/dashboard/dashboard_page.dart';
import 'package:hydro_harvest/screens/system_logs/system_logs_page.dart';
import 'package:hydro_harvest/screens/water_status/water_status_page.dart';
import 'package:hydro_harvest/screens/profile/profile_page.dart';
import 'package:hydro_harvest/services/realtime_sensor_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final RealtimeSensorService _sensorService = RealtimeSensorService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Settings',
                    style: GoogleFonts.lora(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D3436),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ProfilePage()),
                      );
                    },
                    child: const CircleAvatar(
                      backgroundColor: Color(0xFFE8EAF6),
                      child: Icon(Icons.person, color: Color(0xFF283593)),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: StreamBuilder<Map<String, dynamic>>(
                stream: _sensorService.settingsStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          'Error loading settings:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final settings = snapshot.data!;
                  final phSettings = settings['ph'] ?? {'min': 6.5, 'max': 8.5};
                  final turbSettings = settings['turbidity'] ?? {'max': 5.0};
                  final calibSettings = settings['calibration'] ?? {};

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Safe pH Range Configuration
                        _buildSectionTitle('Safe pH Range Configuration'),
                        _buildPhConfiguration(phSettings),
                        const SizedBox(height: 24),

                        // 2. Turbidity Threshold
                        _buildSectionTitle('Turbidity Threshold'),
                        _buildTurbidityConfiguration(turbSettings),
                        const SizedBox(height: 24),

                        // 3. Calibration Options
                        _buildSectionTitle('Calibration Options'),
                        _buildCalibrationOptions(calibSettings),
                        const SizedBox(height: 40),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 3,
        selectedItemColor: const Color(0xFF283593),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.opacity), label: 'Water Status'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'System Logs'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const DashboardPage(),
                transitionDuration: Duration.zero,
              ),
            );
          }
          if (index == 1) {
            Navigator.pushReplacement(context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const WaterStatusPage(),
                transitionDuration: Duration.zero,
              ),
            );
          }
          if (index == 2) {
            Navigator.pushReplacement(context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const SystemLogsPage(),
                transitionDuration: Duration.zero,
              ),
            );
          }
          if (index == 3) return;
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2D3436),
        ),
      ),
    );
  }

  Widget _buildPhConfiguration(Map<dynamic, dynamic> settings) {
    double minPh = (settings['min'] ?? 6.5).toDouble();
    double maxPh = (settings['max'] ?? 8.5).toDouble();

    // Ensure values are within slider bounds
    if (minPh < 0) minPh = 0;
    if (maxPh > 14) maxPh = 14;
    if (minPh > maxPh) minPh = maxPh;

    String status = '✅ Within Range';
    if (minPh < 6.0 || maxPh > 9.0) status = '⚠️ Slightly Outside';
    if (minPh < 5.0 || maxPh > 10.0) status = '❌ Unsafe';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Define the acceptable acidity/alkalinity range for drinkable water.',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Min: ${minPh.toStringAsFixed(1)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('Max: ${maxPh.toStringAsFixed(1)}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          RangeSlider(
            values: RangeValues(minPh, maxPh),
            min: 0,
            max: 14,
            divisions: 140,
            labels: RangeLabels(minPh.toStringAsFixed(1), maxPh.toStringAsFixed(1)),
            activeColor: const Color(0xFF283593),
            onChanged: (RangeValues values) {
              _sensorService.updatePhSettings(values.start, values.end);
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                status,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              TextButton(
                onPressed: () {
                  _sensorService.updatePhSettings(6.5, 8.5);
                },
                child: const Text('Reset to Standard'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTurbidityConfiguration(Map<dynamic, dynamic> settings) {
    double maxTurbidity = (settings['max'] ?? 5.0).toDouble();
    if (maxTurbidity < 0) maxTurbidity = 0;
    if (maxTurbidity > 20) maxTurbidity = 20;

    String status = 'Clear';
    Color statusColor = Colors.green;
    if (maxTurbidity > 5) {
      status = 'Cloudy';
      statusColor = Colors.orange;
    }
    if (maxTurbidity > 10) {
      status = 'Unsafe';
      statusColor = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Set the maximum allowed cloudiness before water is considered unsafe.',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Threshold: ${maxTurbidity.toStringAsFixed(1)} NTU', style: const TextStyle(fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          Slider(
            value: maxTurbidity,
            min: 0,
            max: 20,
            divisions: 40,
            label: maxTurbidity.toStringAsFixed(1),
            activeColor: statusColor,
            onChanged: (value) {
              _sensorService.updateTurbiditySettings(value);
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                _sensorService.updateTurbiditySettings(5.0);
              },
              child: const Text('Reset to Recommended'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalibrationOptions(Map<dynamic, dynamic> settings) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildCalibrationItem('pH Sensor', 'ph', settings),
          const Divider(),
          _buildCalibrationItem('Turbidity Sensor', 'turbidity', settings),
          const Divider(),
          _buildCalibrationItem('Water Level Sensor', 'water_level', settings),
        ],
      ),
    );
  }

  Widget _buildCalibrationItem(String name, String key, Map<dynamic, dynamic> settings) {
    final lastCalibrated = settings['${key}_last_calibrated'];
    final lastDate = lastCalibrated != null 
        ? DateTime.fromMillisecondsSinceEpoch(lastCalibrated)
        : null;
    
    final isDue = lastDate == null || DateTime.now().difference(lastDate).inDays > 30;
    final status = isDue ? 'Calibration Due' : 'Calibrated';
    final statusColor = isDue ? Colors.orange : Colors.green;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  status,
                  style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                if (lastDate != null)
                  Text(
                    'Last: ${lastDate.toString().split(' ')[0]}',
                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                  ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _showCalibrationDialog(name, key),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF283593),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Calibrate'),
          ),
        ],
      ),
    );
  }

  Future<void> _showCalibrationDialog(String name, String key) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Calibrate $name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('1. Clean the sensor probe with distilled water.'),
            const SizedBox(height: 8),
            const Text('2. Place the sensor in the calibration solution.'),
            const SizedBox(height: 8),
            const Text('3. Wait for the reading to stabilize.'),
            const SizedBox(height: 8),
            const Text('4. Press "Calibrate Now" to save the new baseline.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _sensorService.updateCalibrationDate(key);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$name calibrated successfully')),
              );
            },
            child: const Text('Calibrate Now'),
          ),
        ],
      ),
    );
  }
}
