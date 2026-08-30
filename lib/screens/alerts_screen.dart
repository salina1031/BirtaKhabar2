import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/news_provider.dart';
import '../utils/responsive.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context.watch<NewsProvider>().alerts;

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Alerts')),
      body: alerts.isEmpty
          ? const Center(child: Text('No alerts at the moment.'))
          : ResponsiveBody(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: alerts.length,
                itemBuilder: (context, i) {
                  final a = alerts[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: a.severityColor,
                        child: const Icon(Icons.warning, color: Colors.white, size: 20),
                      ),
                      title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(a.description),
                          const SizedBox(height: 4),
                          Text(
                            '${a.area} • ${DateFormat('dd MMM, HH:mm').format(a.timestamp)}'
                            '${a.isActive ? '' : ' • Closed'}',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
    );
  }
}