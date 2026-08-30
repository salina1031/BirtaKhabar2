import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/article_model.dart';
import '../models/alert_model.dart';
import '../models/business_model.dart';
import '../models/tip_model.dart';
import '../services/notification_service.dart';

class NewsProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  List<ArticleModel> _articles = [];
  List<AlertModel> _alerts = [];
  List<BusinessModel> _businesses = [];
  List<TipModel> _pendingTips = [];
  String _selectedCategory = 'All';
  bool _isLoading = true;
  final Set<String> _seenAlertIds = {};

  List<ArticleModel> get articles {
    if (_selectedCategory == 'All') return _articles;
    return _articles.where((a) => a.category == _selectedCategory).toList();
  }

  List<AlertModel> get alerts => _alerts;

  List<AlertModel> get activeAlerts =>
      _alerts.where((a) => a.isActive).toList();

  List<BusinessModel> get businesses {
    final featured = _businesses.where((b) => b.isFeatured).toList();
    final others = _businesses.where((b) => !b.isFeatured).toList();
    return [...featured, ...others];
  }

  List<TipModel> get pendingTips => _pendingTips;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;

  static const List<String> categories = [
    'All',
    'Local',
    'Emergency',
    'Politics',
    'Education',
    'Business',
    'Sports',
    'Culture',
  ];

  StreamSubscription? _articlesSub;
  StreamSubscription? _alertsSub;
  StreamSubscription? _businessesSub;
  StreamSubscription? _tipsSub;

  NewsProvider() {
    _startListeners();
  }

  void _startListeners() {
    _articlesSub = _firestore
        .collection('articles')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snap) {
      _articles = snap.docs.map((d) => ArticleModel.fromFirestore(d)).toList();
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      debugPrint('Articles stream error: $e');
      _isLoading = false;
      notifyListeners();
    });

    _alertsSub = _firestore
        .collection('alerts')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snap) {
      final newAlerts = snap.docs.map((d) => AlertModel.fromFirestore(d)).toList();
      // Trigger local notification for newly seen active alerts
      for (final alert in newAlerts) {
        if (alert.isActive && !_seenAlertIds.contains(alert.id)) {
          _seenAlertIds.add(alert.id);
          _notificationService.showAlert(alert);
        }
      }
      _alerts = newAlerts;
      notifyListeners();
    });

    _businessesSub = _firestore
        .collection('businesses')
        .snapshots()
        .listen((snap) {
      _businesses = snap.docs.map((d) => BusinessModel.fromFirestore(d)).toList();
      notifyListeners();
    });

    _tipsSub = _firestore
        .collection('newsTips')
        .where('status', isEqualTo: 'pending')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snap) {
      _pendingTips = snap.docs.map((d) => TipModel.fromFirestore(d)).toList();
      notifyListeners();
    }, onError: (_) {
      // Index may be missing on first run – fall back to client filter
      _firestore.collection('newsTips').snapshots().listen((snap) {
        _pendingTips = snap.docs
            .map((d) => TipModel.fromFirestore(d))
            .where((t) => t.status == 'pending')
            .toList();
        notifyListeners();
      });
    });
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // ---------- Articles ----------
  Future<void> publishArticle({
    required String title,
    required String content,
    required String category,
    String? imageUrl,
    String? authorId,
    String? authorName,
  }) async {
    await _firestore.collection('articles').add({
      'title': title,
      'content': content,
      'category': category,
      'imageUrl': imageUrl,
      'likeCount': 0,
      'commentCount': 0,
      'timestamp': FieldValue.serverTimestamp(),
      'authorId': authorId,
      'authorName': authorName,
    });
  }

  Future<void> toggleLike(String articleId, String userId) async {
    final reactionRef = _firestore
        .collection('articles')
        .doc(articleId)
        .collection('reactions')
        .doc(userId);
    final articleRef = _firestore.collection('articles').doc(articleId);

    final snap = await reactionRef.get();
    if (snap.exists) {
      await reactionRef.delete();
      await articleRef.update({'likeCount': FieldValue.increment(-1)});
    } else {
      await reactionRef.set({'likedAt': FieldValue.serverTimestamp()});
      await articleRef.update({'likeCount': FieldValue.increment(1)});
    }
  }

  Future<void> addComment(String articleId, String userId, String userName, String text) async {
    await _firestore
        .collection('articles')
        .doc(articleId)
        .collection('comments')
        .add({
      'userId': userId,
      'userName': userName,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
    await _firestore.collection('articles').doc(articleId).update({
      'commentCount': FieldValue.increment(1),
    });
  }

  Stream<List<Map<String, dynamic>>> commentsStream(String articleId) {
    return _firestore
        .collection('articles')
        .doc(articleId)
        .collection('comments')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              final data = d.data();
              data['id'] = d.id;
              return data;
            }).toList());
  }

  // ---------- Alerts ----------
  Future<void> createAlert({
    required String title,
    required String description,
    required String severity,
    required String area,
  }) async {
    await _firestore.collection('alerts').add({
      'title': title,
      'description': description,
      'severity': severity,
      'area': area,
      'isActive': true,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> closeAlert(String alertId) async {
    await _firestore.collection('alerts').doc(alertId).update({'isActive': false});
  }

  // ---------- Tips ----------
  Future<void> submitTip({
    required String userId,
    required String title,
    required String description,
    String? imageUrl,
    String? userName,
  }) async {
    await _firestore.collection('newsTips').add({
      'userId': userId,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'status': 'pending',
      'timestamp': FieldValue.serverTimestamp(),
      'userName': userName,
    });
  }

  Future<void> approveTip(TipModel tip, {String? authorId, String? authorName}) async {
    // Create article from tip
    await publishArticle(
      title: tip.title,
      content: tip.description,
      category: 'Local',
      imageUrl: tip.imageUrl,
      authorId: authorId,
      authorName: authorName ?? tip.userName,
    );
    await _firestore.collection('newsTips').doc(tip.id).update({'status': 'approved'});
  }

  Future<void> rejectTip(String tipId) async {
    await _firestore.collection('newsTips').doc(tipId).update({'status': 'rejected'});
  }

  // ---------- Businesses ----------
  Future<void> addBusiness(BusinessModel business) async {
    await _firestore.collection('businesses').add(business.toMap());
  }

  Future<void> updateBusiness(BusinessModel business) async {
    await _firestore.collection('businesses').doc(business.id).update(business.toMap());
  }

  Future<void> deleteBusiness(String id) async {
    await _firestore.collection('businesses').doc(id).delete();
  }

  @override
  void dispose() {
    _articlesSub?.cancel();
    _alertsSub?.cancel();
    _businessesSub?.cancel();
    _tipsSub?.cancel();
    super.dispose();
  }
}