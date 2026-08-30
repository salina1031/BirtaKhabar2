import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AlertModel {
  final String id;
  final String title;
  final String description;
  final String severity; // 'low' | 'medium' | 'high' | 'critical'
  final String area;
  final bool isActive;
  final DateTime timestamp;

  AlertModel({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.area,
    this.isActive = true,
    required this.timestamp,
  });

  factory AlertModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AlertModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      severity: data['severity'] ?? 'medium',
      area: data['area'] ?? 'Birtamode',
      isActive: data['isActive'] ?? true,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'severity': severity,
      'area': area,
      'isActive': isActive,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }

  Color get severityColor {
    switch (severity.toLowerCase()) {
      case 'critical':
        return Colors.red.shade900;
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }
}
