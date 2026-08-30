import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameCtrl;
  bool _notifyAlerts = true;
  bool _notifyNews = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _notifyAlerts = user?.notifyAlerts ?? true;
    _notifyNews = user?.notifyNews ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await context.read<AuthProvider>().updateProfile(
            name: _nameCtrl.text.trim(),
            notifyAlerts: _notifyAlerts,
            notifyNews: _notifyNews,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const Center(child: Text('Not logged in'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                CircleAvatar(
                  radius: 40,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(height: 12),
                Text(user.email, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
                if (user.isPremium)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Chip(
                      label: Text('Premium'),
                      avatar: Icon(Icons.star, size: 16, color: Colors.amber),
                    ),
                  ),
                const SizedBox(height: 24),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Emergency Alert Notifications'),
                  value: _notifyAlerts,
                  onChanged: (v) => setState(() => _notifyAlerts = v),
                ),
                SwitchListTile(
                  title: const Text('News Notifications'),
                  value: _notifyNews,
                  onChanged: (v) => setState(() => _notifyNews = v),
                ),
                const SizedBox(height: 16),
                // Mock premium toggle (for demo)
                ListTile(
                  leading: const Icon(Icons.workspace_premium),
                  title: const Text('Premium (Mock)'),
                  subtitle: const Text('Hides in-feed ads'),
                  trailing: Switch(
                    value: user.isPremium,
                    onChanged: (v) async {
                      await auth.setPremium(v);
                    },
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save Changes'),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => auth.logout(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Log Out'),
                ),
              ],
            ),
    );
  }
}
