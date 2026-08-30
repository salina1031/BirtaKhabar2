import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/news_provider.dart';
import '../../models/business_model.dart';

class ManageBusinessesTab extends StatefulWidget {
  const ManageBusinessesTab({super.key});

  @override
  State<ManageBusinessesTab> createState() => _ManageBusinessesTabState();
}

class _ManageBusinessesTabState extends State<ManageBusinessesTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  bool _isFeatured = false;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _categoryCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final business = BusinessModel(
        id: '', // will be generated
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        category: _categoryCtrl.text.trim().isEmpty ? 'General' : _categoryCtrl.text.trim(),
        address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
        isFeatured: _isFeatured,
      );
      await context.read<NewsProvider>().addBusiness(business);
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _categoryCtrl.clear();
      _addressCtrl.clear();
      setState(() => _isFeatured = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Business added')),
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
    final businesses = context.watch<NewsProvider>().businesses;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Add Business', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _addressCtrl,
                decoration: const InputDecoration(labelText: 'Address (optional)', border: OutlineInputBorder()),
              ),
              SwitchListTile(
                title: const Text('Featured listing'),
                value: _isFeatured,
                onChanged: (v) => setState(() => _isFeatured = v),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : _add,
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Add Business'),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 32),
        Text('All Businesses', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...businesses.map((b) {
          return ListTile(
            title: Text(b.name),
            subtitle: Text('${b.category} • ${b.phone}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (b.isFeatured) const Icon(Icons.star, color: Colors.amber, size: 20),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => context.read<NewsProvider>().deleteBusiness(b.id),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
