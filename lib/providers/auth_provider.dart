import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/material.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  final fb_auth.FirebaseAuth _firebaseAuth = fb_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _firebaseAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(fb_auth.User? firebaseUser) async {
    if (firebaseUser == null) {
      _currentUser = null;
    } else {
      await _fetchCurrentUser(firebaseUser.uid);
    }
    notifyListeners();
  }

  Future<void> _fetchCurrentUser(String uid) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(uid).get() as DocumentSnapshot<Map<String, dynamic>>;
      if (doc.exists) {
        _currentUser = User.fromFirestore(doc);
      }
    } catch (e) {
      print("Error fetching user: $e");
      _currentUser = null;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        await _fetchCurrentUser(credential.user!.uid);
        return true;
      }
      return false;
    } on fb_auth.FirebaseAuthException catch (e) {
      // Handle specific Firebase auth errors (e.g., user-not-found, wrong-password)
      print(e.message);
      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<bool> register(String fullName, String email, String contact, String password, String role) async {
    try {
      // 1. Create user in Firebase Auth
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        return false;
      }

      // 2. Create our User model
      final newUser = User(
        id: credential.user!.uid,
        fullName: fullName,
        email: email,
        contactNumber: contact,
        role: role,
      );

      // 3. Save user data to Firestore
      await _firestore.collection('users').doc(newUser.id).set(newUser.toFirestore());

      return true;
    } on fb_auth.FirebaseAuthException catch (e) {
      // Handle errors like email-already-in-use
      print(e.message);
      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    _currentUser = null;
    notifyListeners();
  }
}
