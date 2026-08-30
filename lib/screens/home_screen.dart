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
import '../widgets/premium_banner.dart';
import '../utils/responsive.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onOpenAlerts;

  const HomeScreen({super.key, this.onOpenAlerts});

  @override
  Widget build(BuildContext context) {
    final news = context.watch<NewsProvider>();
    final auth = context.watch<AuthProvider>();
    final isPremium = auth.user?.isPremium ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.newspaper, size: 22),
            SizedBox(width: 8),
            Text('BirtaKhabar'),
          ],
        ),
        actions: [
          if (isPremium)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Chip(
                avatar: Icon(
                  Icons.workspace_premium,
                  size: 16,
                  color: Color(0xFFFFB300),
                ),
                label: Text(
                  'Premium',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                visualDensity: VisualDensity.compact,
                backgroundColor: Color(0xFFFFF8E1),
              ),
            ),
          IconButton(
            tooltip: 'Alerts',
            icon: news.activeAlerts.isEmpty
                ? const Icon(Icons.notifications_none)
                : Badge(
                    label: Text('${news.activeAlerts.length}'),
                    child: const Icon(Icons.notifications_active),
                  ),
            onPressed: () {
              if (onOpenAlerts != null) {
                onOpenAlerts!();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Open the Alerts tab below')),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (news.activeAlerts.isNotEmpty) const AlertBanner(),
          if (!isPremium) const PremiumBanner(),
          const CategoryChips(),
          Expanded(
            child: news.isLoading
                ? const Center(child: CircularProgressIndicator())
                : news.articles.isEmpty
                    ? const _EmptyFeed()
                    : ResponsiveBody(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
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
                            return _ArticleCard(
                              article: news.articles[articleIndex],
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  int _itemCount(int articleCount, bool isPremium) {
    if (isPremium) return articleCount;
    return articleCount + (articleCount ~/ 4);
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.article_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No articles yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Admins can publish local Birtamode & Nepal news from the dashboard.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final ArticleModel article;
  const _ArticleCard({required this.article});

  double _imageHeight(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    // Responsive cover height: phone ~180–200, tablet/desktop slightly taller
    if (w >= 900) return 260;
    if (w >= 600) return 220;
    return (w * 0.48).clamp(160.0, 200.0);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final news = context.read<NewsProvider>();
    final primary = Theme.of(context).colorScheme.primary;
    final imgH = _imageHeight(context);
    final hasImage =
        article.imageUrl != null && article.imageUrl!.trim().isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage)
            SizedBox(
              width: double.infinity,
              height: imgH,
              child: CachedNetworkImage(
                imageUrl: article.imageUrl!,
                width: double.infinity,
                height: imgH,
                fit: BoxFit.cover,
                memCacheWidth: 1200,
                placeholder: (_, __) => Container(
                  height: imgH,
                  color: Colors.grey[200],
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: imgH,
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(Icons.broken_image_outlined, size: 48),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        article.category,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: primary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      DateFormat('dd MMM, HH:mm').format(article.timestamp),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  article.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  article.content,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[800], height: 1.4),
                ),
                const SizedBox(height: 8),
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
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.comment_outlined, size: 20),
                      onPressed: () => _showComments(context, article),
                    ),
                    Text('${article.commentCount}'),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.share_outlined, size: 20),
                      onPressed: () {
                        Share.share(
                          '${article.title}\n\n${article.content}\n\n— BirtaKhabar',
                        );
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => _CommentsSheet(article: article),
    );
  }
}

class _CommentsSheet extends StatefulWidget {
  final ArticleModel article;
  const _CommentsSheet({required this.article});

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _ctrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final auth = context.read<AuthProvider>();
    final news = context.read<NewsProvider>();
    if (auth.user == null) return;
    setState(() => _sending = true);
    try {
      await news.addComment(
        widget.article.id,
        auth.user!.uid,
        auth.user!.name,
        text,
      );
      _ctrl.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final news = context.read<NewsProvider>();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxH = MediaQuery.of(context).size.height * 0.75;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: maxH,
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Comments · ${widget.article.title}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: news.commentsStream(widget.article.id),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final comments = snap.data ?? [];
                  if (comments.isEmpty) {
                    return const Center(child: Text('No comments yet. Be first!'));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: comments.length,
                    separatorBuilder: (_, __) => const Divider(height: 16),
                    itemBuilder: (context, i) {
                      final c = comments[i];
                      final ts = c['timestamp'];
                      String time = '';
                      if (ts != null) {
                        try {
                          final dt = (ts as dynamic).toDate() as DateTime;
                          time = DateFormat('dd MMM, HH:mm').format(dt);
                        } catch (_) {}
                      }
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          c['userName']?.toString() ?? 'User',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(c['text']?.toString() ?? ''),
                        trailing: time.isEmpty
                            ? null
                            : Text(
                                time,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                      );
                    },
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                        hintText: 'Write a comment…',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      minLines: 1,
                      maxLines: 3,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdCard extends StatelessWidget {
  const _AdCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF1A237E),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.campaign, color: Colors.white70),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Sponsored · Support local media with Premium (ad-free)',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text('Learn more', style: TextStyle(color: Color(0xFFFFB300))),
            ),
          ],
        ),
      ),
    );
  }
}