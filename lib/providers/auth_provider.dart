import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _user;
  bool _isLoading = true;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _user = null;
      _isLoading = false;
      notifyListeners();
      return;
    }
    try {
      final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      if (doc.exists) {
        _user = UserModel.fromFirestore(doc);
      } else {
        // Create profile if missing (edge case)
        _user = UserModel(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ?? 'User',
          email: firebaseUser.email ?? '',
        );
        await _firestore.collection('users').doc(firebaseUser.uid).set(_user!.toMap());
      }
    } catch (e) {
      _error = e.toString();
      _user = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final doc = await _firestore.collection('users').doc(cred.user!.uid).get();
      _user = UserModel.fromFirestore(doc);
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Login failed';
      rethrow;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String name, String email, String password) async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final newUser = UserModel(
        uid: cred.user!.uid,
        name: name.trim(),
        email: email.trim(),
        role: 'user',
      );
      await _firestore.collection('users').doc(cred.user!.uid).set(newUser.toMap());
      _user = newUser;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Registration failed';
      rethrow;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    bool? notifyAlerts,
    bool? notifyNews,
  }) async {
    if (_user == null) return;
    final updated = _user!.copyWith(
      name: name,
      notifyAlerts: notifyAlerts,
      notifyNews: notifyNews,
    );
    await _firestore.collection('users').doc(_user!.uid).update({
      if (name != null) 'name': name,
      if (notifyAlerts != null) 'notifyAlerts': notifyAlerts,
      if (notifyNews != null) 'notifyNews': notifyNews,
    });
    _user = updated;
    notifyListeners();
  }

  /// Call this once from Firebase Console or a secure admin script
  /// to promote a user to admin by setting role = 'admin'.
  Future<void> setPremium(bool value) async {
    if (_user == null) return;
    await _firestore.collection('users').doc(_user!.uid).update({'isPremium': value});
    _user = _user!.copyWith(isPremium: value);
    notifyListeners();
  }
}
