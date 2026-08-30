import 'package:cloud_firestore/cloud_firestore.dart';

class ArticleModel {
  final String id;
  final String title;
  final String content;
  final String category;
  final String? imageUrl;
  final int likeCount;
  final int commentCount;
  final DateTime timestamp;
  final String? authorId;
  final String? authorName;

  ArticleModel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.imageUrl,
    this.likeCount = 0,
    this.commentCount = 0,
    required this.timestamp,
    this.authorId,
    this.authorName,
  });

  factory ArticleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ArticleModel(
      id: doc.id,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      category: data['category'] ?? 'General',
      imageUrl: data['imageUrl'],
      likeCount: data['likeCount'] ?? 0,
      commentCount: data['commentCount'] ?? 0,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      authorId: data['authorId'],
      authorName: data['authorName'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'imageUrl': imageUrl,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'timestamp': FieldValue.serverTimestamp(),
      'authorId': authorId,
      'authorName': authorName,
    };
  }
}
