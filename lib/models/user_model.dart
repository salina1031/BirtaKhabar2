import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // 'user' | 'admin'
  final bool isPremium;
  final bool notifyAlerts;
  final bool notifyNews;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.role = 'user',
    this.isPremium = false,
    this.notifyAlerts = true,
    this.notifyNews = true,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'user',
      isPremium: data['isPremium'] ?? false,
      notifyAlerts: data['notifyAlerts'] ?? true,
      notifyNews: data['notifyNews'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'isPremium': isPremium,
      'notifyAlerts': notifyAlerts,
      'notifyNews': notifyNews,
    };
  }

  UserModel copyWith({
    String? name,
    String? role,
    bool? isPremium,
    bool? notifyAlerts,
    bool? notifyNews,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      role: role ?? this.role,
      isPremium: isPremium ?? this.isPremium,
      notifyAlerts: notifyAlerts ?? this.notifyAlerts,
      notifyNews: notifyNews ?? this.notifyNews,
    );
  }

  bool get isAdmin => role == 'admin';
}
