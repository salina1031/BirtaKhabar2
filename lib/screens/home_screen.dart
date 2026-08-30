import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/news_provider.dart';
import '../models/article_model.dart';
import '../widgets/category_chips.dart';
import '../widgets/alert_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final news = context.watch<NewsProvider>();
    final auth = context.watch<AuthProvider>();
    final isPremium = auth.user?.isPremium ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BirtaKhabar'),
        actions: [
          if (news.activeAlerts.isNotEmpty)
            IconButton(
              icon: Badge(
                label: Text('${news.activeAlerts.length}'),
                child: const Icon(Icons.notifications_active),
              ),
              onPressed: () {},
            ),
        ],
      ),
      body: Column(
        children: [
          if (news.activeAlerts.isNotEmpty) const AlertBanner(),
          const CategoryChips(),
          Expanded(
            child: news.isLoading
                ? const Center(child: CircularProgressIndicator())
                : news.articles.isEmpty
                    ? const Center(child: Text('No articles yet. Check back soon.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _itemCount(news.articles.length, isPremium),
                        itemBuilder: (context, index) {
                          if (!isPremium && (index + 1) % 5 == 0) {
                            return const _AdCard();
                          }
                          final articleIndex = isPremium
                              ? index
                              : index - (index ~/ 5);
                          if (articleIndex >= news.articles.length) {
                            return const SizedBox.shrink();
                          }
                          return _ArticleCard(article: news.articles[articleIndex]);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  int _itemCount(int articleCount, bool isPremium) {
    if (isPremium) return articleCount;
    // Insert an ad every 4 articles → every 5th slot
    return articleCount + (articleCount ~/ 4);
  }
}

class _ArticleCard extends StatelessWidget {
  final ArticleModel article;
  const _ArticleCard({required this.article});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final news = context.read<NewsProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (article.imageUrl != null && article.imageUrl!.isNotEmpty)
            CachedNetworkImage(
              imageUrl: article.imageUrl!,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                height: 180,
                color: Colors.grey[200],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (_, __, ___) => Container(
                height: 180,
                color: Colors.grey[300],
                child: const Icon(Icons.broken_image, size: 48),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(
                      label: Text(article.category, style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                    ),
                    const Spacer(),
                    Text(
                      DateFormat('dd MMM, HH:mm').format(article.timestamp),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  article.title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  article.content,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[800]),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.thumb_up_outlined, size: 20),
                      onPressed: () {
                        if (auth.user != null) {
                          news.toggleLike(article.id, auth.user!.uid);
                        }
                      },
                    ),
                    Text('${article.likeCount}'),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.comment_outlined, size: 20),
                      onPressed: () => _showComments(context, article),
                    ),
                    Text('${article.commentCount}'),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.share_outlined, size: 20),
                      onPressed: () {
                        Share.share('${article.title}\n\n${article.content}');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showComments(BuildContext context, ArticleModel article) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Comments', style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                decoration: InputDecoration(
                  hintText: 'Write a comment…',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      final auth = context.read<AuthProvider>();
                      final news = context.read<NewsProvider>();
                      if (ctrl.text.trim().isNotEmpty && auth.user != null) {
                        news.addComment(
                          article.id,
                          auth.user!.uid,
                          auth.user!.name,
                          ctrl.text.trim(),
                        );
                        Navigator.pop(ctx);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

class _AdCard extends StatelessWidget {
  const _AdCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.amber.shade50,
      margin: const EdgeInsets.only(bottom: 12),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.campaign, color: Colors.orange),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Sponsored • Support local businesses. Go Premium to remove ads.',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
