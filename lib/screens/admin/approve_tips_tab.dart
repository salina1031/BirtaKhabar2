import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/news_provider.dart';

class ApproveTipsTab extends StatelessWidget {
  const ApproveTipsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final tips = context.watch<NewsProvider>().pendingTips;

    if (tips.isEmpty) {
      return const Center(child: Text('No pending tips.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: tips.length,
      itemBuilder: (context, i) {
        final tip = tips[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tip.imageUrl != null && tip.imageUrl!.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: tip.imageUrl!,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tip.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(tip.description),
                    const SizedBox(height: 6),
                    Text(
                      'By ${tip.userName ?? tip.userId} • ${DateFormat('dd MMM, HH:mm').format(tip.timestamp)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () async {
                              final auth = context.read<AuthProvider>();
                              await context.read<NewsProvider>().approveTip(
                                    tip,
                                    authorId: auth.user?.uid,
                                    authorName: auth.user?.name,
                                  );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Tip approved & published')),
                                );
                              }
                            },
                            icon: const Icon(Icons.check),
                            label: const Text('Approve'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await context.read<NewsProvider>().rejectTip(tip.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Tip rejected')),
                                );
                              }
                            },
                            icon: const Icon(Icons.close),
                            label: const Text('Reject'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
