import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/news_provider.dart';
import '../models/business_model.dart';
import '../utils/responsive.dart';

class BusinessScreen extends StatelessWidget {
  const BusinessScreen({super.key});

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final businesses = context.watch<NewsProvider>().businesses;

    return Scaffold(
      appBar: AppBar(title: const Text('Local Businesses')),
      body: businesses.isEmpty
          ? const Center(child: Text('No businesses listed yet.'))
          : ResponsiveBody(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: businesses.length,
                itemBuilder: (context, i) {
                  final b = businesses[i];
                  return _BusinessCard(business: b, onCall: () => _call(b.phone));
                },
              ),
            ),
    );
  }
}

class _BusinessCard extends StatelessWidget {
  final BusinessModel business;
  final VoidCallback onCall;
  const _BusinessCard({required this.business, required this.onCall});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: business.isFeatured
              ? Colors.amber.shade200
              : Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            business.isFeatured ? Icons.star : Icons.store,
            color: business.isFeatured ? Colors.orange : null,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(business.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            if (business.isFeatured)
              const Chip(
                label: Text('Featured', style: TextStyle(fontSize: 10)),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(business.category),
            if (business.address != null)
              Text(business.address!, style: const TextStyle(fontSize: 12)),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.phone, color: Colors.green),
          onPressed: onCall,
        ),
        isThreeLine: business.address != null,
      ),
    );
  }
}