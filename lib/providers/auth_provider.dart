import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/models/user_model.dart';

class AppAuthProvider extends ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _currentUserModel;
  bool _isLoading = true;

  AppAuthProvider() {
    // Hook initialization routing handler immediately inside engine initialization lifecycle
    _firebaseAuth.authStateChanges().listen(_onAuthStateContextChanged);
  }

  UserModel? get currentUser => _currentUserModel;
  bool get isAuthenticated => _currentUserModel != null;
  bool get isLoading => _isLoading;

  Future<void> _onAuthStateContextChanged(User? firebaseUser) async {
    _isLoading = true;
    notifyListeners();

    if (firebaseUser == null) {
      _currentUserModel = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    await reloadActiveUserContext(firebaseUser.uid);
  }

  Future<void> reloadActiveUserContext(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _currentUserModel = UserModel.fromFirestore(doc);
      } else {
        _currentUserModel = null;
      }
    } catch (_) {
      _currentUserModel = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> registerUserAccount({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    try {
      UserCredential credentials = await _firebaseAuth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );

      UserModel freshUser = UserModel(
        uid: credentials.user!.uid,
        name: name.trim(),
        email: email.trim(),
        role: role,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('users')
          .doc(credentials.user!.uid)
          .set(freshUser.toFirestore());

      return null; // Success execution flag mapping
    } on FirebaseException catch (e) {
      return e.message ??
          "An unexpected authentication fault manifest occurred.";
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> executeSystemLogin(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseException catch (e) {
      return e.message ??
          "Authentication failed. Check your configuration parameters.";
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> performSystemLogout() async {
    _isLoading = true;
    notifyListeners();
    await _firebaseAuth.signOut();
  }
}
