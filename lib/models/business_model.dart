import 'package:cloud_firestore/cloud_firestore.dart';

class BusinessModel {
  final String id;
  final String name;
  final String phone;
  final String category;
  final String? address;
  final String? description;
  final bool isFeatured;
  final String? imageUrl;

  BusinessModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.category,
    this.address,
    this.description,
    this.isFeatured = false,
    this.imageUrl,
  });

  factory BusinessModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return BusinessModel(
      id: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      category: data['category'] ?? 'General',
      address: data['address'],
      description: data['description'],
      isFeatured: data['isFeatured'] ?? false,
      imageUrl: data['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'category': category,
      'address': address,
      'description': description,
      'isFeatured': isFeatured,
      'imageUrl': imageUrl,
    };
  }
}
