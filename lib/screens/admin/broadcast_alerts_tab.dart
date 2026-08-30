import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/news_provider.dart';

class BroadcastAlertsTab extends StatefulWidget {
  const BroadcastAlertsTab({super.key});

  @override
  State<BroadcastAlertsTab> createState() => _BroadcastAlertsTabState();
}

class _BroadcastAlertsTabState extends State<BroadcastAlertsTab> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _areaCtrl = TextEditingController(text: 'Birtamode');
  String _severity = 'medium';
  bool _loading = false;

  static const _severities = ['low', 'medium', 'high', 'critical'];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _areaCtrl.dispose();
    super.dispose();
  }

  Future<void> _broadcast() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await context.read<NewsProvider>().createAlert(
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            severity: _severity,
            area: _areaCtrl.text.trim(),
          );
      _titleCtrl.clear();
      _descCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alert broadcasted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alerts = context.watch<NewsProvider>().alerts;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Create New Alert', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _severity,
                      decoration: const InputDecoration(
                        labelText: 'Severity',
                        border: OutlineInputBorder(),
                      ),
                      items: _severities
                          .map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase())))
                          .toList(),
                      onChanged: (v) => setState(() => _severity = v!),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _areaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Area',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : _broadcast,
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Broadcast Alert'),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 32),
        Text('Active & Recent Alerts', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...alerts.map((a) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: a.severityColor,
              radius: 16,
              child: const Icon(Icons.warning, size: 16, color: Colors.white),
            ),
            title: Text(a.title),
            subtitle: Text(
              '${a.area} • ${DateFormat('dd MMM HH:mm').format(a.timestamp)}'
              '${a.isActive ? '' : ' (closed)'}',
            ),
            trailing: a.isActive
                ? TextButton(
                    onPressed: () => context.read<NewsProvider>().closeAlert(a.id),
                    child: const Text('Close'),
                  )
                : null,
          );
        }),
      ],
    );
  }
}
