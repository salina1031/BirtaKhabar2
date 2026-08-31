import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/news_provider.dart';
import '../../services/cloudinary_service.dart';

class PublishNewsTab extends StatefulWidget {
  const PublishNewsTab({super.key});

  @override
  State<PublishNewsTab> createState() => _PublishNewsTabState();
}

class _PublishNewsTabState extends State<PublishNewsTab> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  String _category = 'Local';
  XFile? _image;
  bool _loading = false;

  static const _categories = [
    'Local',
    'National',
    'Emergency',
    'Politics',
    'Education',
    'Business',
    'Sports',
    'Culture',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file != null) {
      setState(() {
        _image = file;
        // Picked file overrides pasted URL for clarity
        _imageUrlCtrl.clear();
      });
    }
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final auth = context.read<AuthProvider>();
    final news = context.read<NewsProvider>();

    try {
      String? imageUrl;

      // 1) Gallery upload → Cloudinary (preferred if file selected)
      if (_image != null) {
        imageUrl = await CloudinaryService.uploadImage(_image!);
      } else {
        // 2) Or use pasted URL
        final pasted = _imageUrlCtrl.text.trim();
        if (pasted.isNotEmpty) {
          final uri = Uri.tryParse(pasted);
          if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
            throw Exception('Image URL must start with http:// or https://');
          }
          imageUrl = pasted;
        }
      }

      await news.publishArticle(
        title: _titleCtrl.text.trim(),
        content: _contentCtrl.text.trim(),
        category: _category,
        imageUrl: imageUrl,
        authorId: auth.user?.uid,
        authorName: auth.user?.name,
      );

      _titleCtrl.clear();
      _contentCtrl.clear();
      _imageUrlCtrl.clear();
      setState(() => _image = null);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Article published')),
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contentCtrl,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Content',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            const Text(
              'Cover image (optional)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _imageUrlCtrl,
              enabled: _image == null,
              decoration: InputDecoration(
                labelText: 'Image URL',
                hintText: 'https://example.com/photo.jpg',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.link),
                helperText: _image != null
                    ? 'Clear the selected file to use a URL instead'
                    : 'Paste a direct image link, or pick a file below',
              ),
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            if (_image != null)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: kIsWeb
                        ? Image.network(
                            _image!.path,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 180,
                              color: Colors.grey.shade200,
                              alignment: Alignment.center,
                              child: const Text('Image selected'),
                            ),
                          )
                        : Image.file(
                            File(_image!.path),
                            height: 180,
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
              )
            else if (_imageUrlCtrl.text.trim().isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  _imageUrlCtrl.text.trim(),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 100,
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    child: const Text(
                      'Could not preview URL (still OK to publish)',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loading ? null : _pickImage,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(
                _image == null
                    ? 'Upload from gallery (Cloudinary)'
                    : 'Change image',
              ),
            ),
            if (!CloudinaryService.isConfigured) ...[
              const SizedBox(height: 8),
              Text(
                'Cloudinary not set → use Image URL only, or configure '
                'lib/services/cloudinary_service.dart',
                style: TextStyle(fontSize: 12, color: Colors.orange.shade800),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loading ? null : _publish,
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Publish Article'),
            ),
          ],
        ),
      ),
    );
  }
}