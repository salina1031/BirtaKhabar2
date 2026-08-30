import 'package:cloud_firestore/cloud_firestore.dart';

class TipModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String? imageUrl;
  final String status; // 'pending' | 'approved' | 'rejected'
  final DateTime timestamp;
  final String? userName;

  TipModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    this.imageUrl,
    this.status = 'pending',
    required this.timestamp,
    this.userName,
  });

  factory TipModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return TipModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'],
      status: data['status'] ?? 'pending',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      userName: data['userName'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'status': status,
      'timestamp': FieldValue.serverTimestamp(),
      'userName': userName,
    };
  }
}
