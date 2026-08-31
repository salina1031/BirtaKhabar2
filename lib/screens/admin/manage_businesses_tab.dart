import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/news_provider.dart';
import '../../models/business_model.dart';
import '../../services/cloudinary_service.dart';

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
  XFile? _image;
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

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (file != null) setState(() => _image = file);
  }

  Future<void> _add() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      String? imageUrl;
      if (_image != null) {
        imageUrl = await CloudinaryService.uploadImage(
          _image!,
          folder: 'birtakhabar/businesses',
        );
      }

      final business = BusinessModel(
        id: '',
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        category: _categoryCtrl.text.trim().isEmpty
            ? 'General'
            : _categoryCtrl.text.trim(),
        address: _addressCtrl.text.trim().isEmpty
            ? null
            : _addressCtrl.text.trim(),
        isFeatured: _isFeatured,
        imageUrl: imageUrl,
      );
      await context.read<NewsProvider>().addBusiness(business);
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _categoryCtrl.clear();
      _addressCtrl.clear();
      setState(() {
        _isFeatured = false;
        _image = null;
      });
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _addressCtrl,
                decoration: const InputDecoration(
                  labelText: 'Address (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              if (_image != null)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: kIsWeb
                          ? Image.network(
                              _image!.path,
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 100,
                                color: Colors.grey.shade200,
                                alignment: Alignment.center,
                                child: const Text('Image selected'),
                              ),
                            )
                          : Image.file(
                              File(_image!.path),
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black54,
                        ),
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => setState(() => _image = null),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _loading ? null : _pickImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  _image == null
                      ? 'Upload photo (Cloudinary)'
                      : 'Change photo',
                ),
              ),
              if (!CloudinaryService.isConfigured) ...[
                const SizedBox(height: 6),
                Text(
                  'Set Cloudinary in lib/services/cloudinary_service.dart',
                  style: TextStyle(fontSize: 12, color: Colors.orange.shade800),
                ),
              ],
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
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
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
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
            leading: b.imageUrl != null && b.imageUrl!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      b.imageUrl!,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.store, size: 32),
                    ),
                  )
                : const CircleAvatar(child: Icon(Icons.store)),
            title: Text(b.name),
            subtitle: Text('${b.category} • ${b.phone}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (b.isFeatured)
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () =>
                      context.read<NewsProvider>().deleteBusiness(b.id),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}