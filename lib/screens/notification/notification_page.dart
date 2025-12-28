import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hydro_harvest/services/realtime_sensor_service.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RealtimeSensorService _sensorService = RealtimeSensorService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3436)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Alerts & Notifications',
          style: GoogleFonts.lora(
            color: const Color(0xFF2D3436),
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF283593),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF283593),
          isScrollable: true,
          tabs: const [
            Tab(text: 'All Alerts'),
            Tab(text: 'Critical'),
            Tab(text: 'Warnings'),
            Tab(text: 'Resolved'),
          ],
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _sensorService.alertsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allAlerts = snapshot.data!;
          
          // Filter alerts based on tabs
          final criticalAlerts = allAlerts.where((a) => a['severity'] == 'critical').toList();
          final warningAlerts = allAlerts.where((a) => a['severity'] == 'warning').toList();
          final resolvedAlerts = allAlerts.where((a) => a['status'] == 'resolved').toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildAlertList(allAlerts),
              _buildAlertList(criticalAlerts),
              _buildAlertList(warningAlerts),
              _buildAlertList(resolvedAlerts),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAlertList(List<Map<String, dynamic>> alerts) {
    if (alerts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No alerts found',
              style: TextStyle(color: Colors.grey[500], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final alert = alerts[index];
        return _buildAlertCard(alert);
      },
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> alert) {
    final severity = alert['severity'] as String;
    final type = alert['type'] as String;
    final message = alert['message'] as String;
    final timestamp = alert['timestamp'] as String; // Assuming ISO string or formatted
    final isResolved = alert['status'] == 'resolved';

    Color cardColor;
    Color iconColor;
    IconData iconData;

    switch (severity) {
      case 'critical':
        cardColor = Colors.red.shade50;
        iconColor = Colors.red;
        iconData = Icons.warning_rounded;
        break;
      case 'warning':
        cardColor = Colors.orange.shade50;
        iconColor = Colors.orange;
        iconData = Icons.info_outline;
        break;
      default:
        cardColor = Colors.blue.shade50;
        iconColor = Colors.blue;
        iconData = Icons.info;
    }

    if (isResolved) {
      cardColor = Colors.grey.shade100;
      iconColor = Colors.grey;
      iconData = Icons.check_circle_outline;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: iconColor.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        type,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isResolved ? Colors.grey[700] : Colors.black87,
                        ),
                      ),
                      Text(
                        timestamp,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.grey[800],
                      fontSize: 14,
                    ),
                  ),
                  if (!isResolved) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          // TODO: Implement acknowledge/resolve logic
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: iconColor,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Acknowledge'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
