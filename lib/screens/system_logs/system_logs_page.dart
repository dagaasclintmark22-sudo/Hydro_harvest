import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hydro_harvest/screens/dashboard/dashboard_page.dart';
import 'package:hydro_harvest/screens/water_status/water_status_page.dart';
import 'package:hydro_harvest/screens/settings/settings_page.dart';
import 'package:hydro_harvest/screens/profile/profile_page.dart';
import 'package:hydro_harvest/services/realtime_sensor_service.dart';

class SystemLogsPage extends StatefulWidget {
  const SystemLogsPage({super.key});

  @override
  State<SystemLogsPage> createState() => _SystemLogsPageState();
}

class _SystemLogsPageState extends State<SystemLogsPage> {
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
                    'System Health',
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sensor Status Section
                    _buildSectionTitle('Sensor Status'),
                    StreamBuilder<Map<String, String>>(
                      stream: _sensorService.sensorStatusStream,
                      builder: (context, snapshot) {
                        final status = snapshot.data ?? {
                          'ph': 'Checking...',
                          'turbidity': 'Checking...',
                          'waterLevel': 'Checking...',
                        };
                        return Container(
                          padding: const EdgeInsets.all(16),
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
                              _buildStatusRow('pH Sensor', status['ph'] ?? 'Unknown'),
                              const Divider(),
                              _buildStatusRow('Turbidity Sensor', status['turbidity'] ?? 'Unknown'),
                              const Divider(),
                              _buildStatusRow('Water Level Sensor', status['waterLevel'] ?? 'Unknown'),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // UV Lamp Runtime Section
                    _buildSectionTitle('UV Lamp Runtime'),
                    StreamBuilder<int>(
                      stream: _sensorService.uvRuntimeStream,
                      builder: (context, snapshot) {
                        final hours = snapshot.data ?? 0;
                        // Assuming replacement every 9000 hours (typical for UV lamps)
                        final maxHours = 9000;
                        final remaining = maxHours - hours;
                        final progress = (hours / maxHours).clamp(0.0, 1.0);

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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$hours Hours Used',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D3436),
                                    ),
                                  ),
                                  Text(
                                    '${(progress * 100).toInt()}%',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              LinearProgressIndicator(
                                value: progress,
                                backgroundColor: Colors.grey[200],
                                color: progress > 0.9 ? Colors.red : Colors.blue,
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                remaining > 0 
                                  ? 'Replace in approx. $remaining hours' 
                                  : 'Replacement needed immediately',
                                style: TextStyle(
                                  color: remaining > 0 ? Colors.grey[600] : Colors.red,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Filter Usage Time Section
                    _buildSectionTitle('Filter Usage Time'),
                    StreamBuilder<Map<String, int>>(
                      stream: _sensorService.maintenanceStream,
                      builder: (context, snapshot) {
                        final maintenanceData = snapshot.data ?? {};
                        return Column(
                          children: [
                            _buildFilterUsageItem('Gravel', 'gravel', maintenanceData),
                            _buildFilterUsageItem('Sand', 'sand', maintenanceData),
                            _buildFilterUsageItem('Charcoal', 'charcoal', maintenanceData),
                            _buildFilterUsageItem('Calcite', 'calcite', maintenanceData),
                            _buildFilterUsageItem('Sediment Filter', 'sediment_filter', maintenanceData),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Error Logs Section
                    _buildSectionTitle('Error Logs'),
                    StreamBuilder<List<Map<String, String>>>(
                      stream: _sensorService.errorLogsStream,
                      builder: (context, snapshot) {
                        final logs = snapshot.data ?? [];
                        
                        if (logs.isEmpty) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.green.withOpacity(0.3)),
                            ),
                            child: Column(
                              children: const [
                                Icon(Icons.check_circle_outline, color: Colors.green, size: 40),
                                SizedBox(height: 8),
                                Text(
                                  'No active errors',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: logs.map((log) => _buildErrorLogItem(log)).toList(),
                        );
                      },
                    ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 2,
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

          if (index == 2) return;

          if (index == 3) {
            Navigator.pushReplacement(context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const SettingsPage(),
                transitionDuration: Duration.zero,
              ),
            );
          }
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

  Widget _buildStatusRow(String sensorName, String status) {
    final isOk = status == 'OK';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            sensorName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF2D3436),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: isOk ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  isOk ? Icons.check_circle : Icons.error,
                  size: 16,
                  color: isOk ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 6),
                Text(
                  status,
                  style: TextStyle(
                    color: isOk ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterUsageItem(String name, String key, Map<String, int> data) {
    final lastReplaced = data[key];
    final lastDate = lastReplaced != null 
        ? DateTime.fromMillisecondsSinceEpoch(lastReplaced)
        : DateTime.now().subtract(const Duration(days: 61)); // Default to expired
    
    final nextReplaceDate = lastDate.add(const Duration(days: 60));
    final daysRemaining = nextReplaceDate.difference(DateTime.now()).inDays;
    
    final isExpired = daysRemaining <= 0;
    final statusColor = isExpired ? Colors.red : Colors.green;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF2D3436),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isExpired ? 'Replace Now' : '$daysRemaining days left',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _showMaintenanceOptions(name, key),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF283593),
              backgroundColor: const Color(0xFFE8EAF6),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Manage'),
          ),
        ],
      ),
    );
  }

  Future<void> _showMaintenanceOptions(String name, String key) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Manage $name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Choose an action for the $name filter:'),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.refresh, color: Colors.blue),
              title: const Text('Reset Timer'),
              subtitle: const Text('Use after standard replacement'),
              onTap: () {
                _sensorService.updateMaintenanceDate(key);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$name timer reset successfully')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.upgrade, color: Colors.orange),
              title: const Text('Custom Replacement'),
              subtitle: const Text('Force reset for upgrade/early change'),
              onTap: () {
                _sensorService.updateMaintenanceDate(key);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$name status updated (Custom)')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorLogItem(Map<String, String> log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log['title'] ?? 'Error',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  log['message'] ?? '',
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  log['timestamp'] ?? '',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}