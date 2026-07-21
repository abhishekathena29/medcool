import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:medcool/core/models/app_user_profile.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance {
    _authSubscription = _auth!.authStateChanges().listen(_handleAuthState);
  }

  AuthProvider.test({
    bool authenticated = false,
    String displayName = 'Test User',
    String deviceName = 'Test Device',
    String email = 'test@example.com',
  }) : _auth = null,
       _firestore = null {
    _isInitializing = false;
    if (authenticated) {
      _userId = 'test-user';
      _email = email;
      _profile = AppUserProfile(
        uid: _userId!,
        email: email,
        displayName: displayName,
        deviceName: deviceName,
      );
    }
  }

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _profileSubscription;

  User? _firebaseUser;
  String? _userId;
  String? _email;
  AppUserProfile? _profile;
  bool _isInitializing = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;
  bool get isAuthenticated => _userId != null;
  String? get errorMessage => _errorMessage;
  String? get userId => _userId;
  String get email => _email ?? _profile?.email ?? '';
  String get displayName => _profile?.displayName.isNotEmpty == true
      ? _profile!.displayName
      : (_firebaseUser?.displayName ?? 'MedCool User');
  String get deviceName => _profile?.deviceName ?? '';

  /// Every account is tied to a single device. The device identifier is derived
  /// deterministically from the user's uid so the user is automatically mapped
  /// to their device — no manual device name entry is required.
  static String deviceIdForUid(String uid) {
    final suffix = uid.length >= 6 ? uid.substring(0, 6) : uid;
    return 'MC-${suffix.toUpperCase()}';
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _submit(() async {
      final credential = await _auth!.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;
      _userId = uid;
      _email = credential.user?.email ?? email.trim();
      await _saveProfile(
        uid: uid,
        email: credential.user!.email ?? email.trim(),
        displayName: credential.user!.displayName ?? email.split('@').first,
        deviceName: deviceIdForUid(uid),
        merge: true,
      );
    });
  }

  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    await _submit(() async {
      final credential = await _auth!.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;
      _userId = uid;
      _email = email.trim();
      await credential.user?.updateDisplayName(name.trim());
      // Map this user to their device automatically at sign-up time.
      await _saveProfile(
        uid: uid,
        email: email.trim(),
        displayName: name.trim(),
        deviceName: deviceIdForUid(uid),
        merge: false,
      );
    });
  }

  /// Clears any pending error message (e.g. when switching between the
  /// login and sign-up forms).
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _profileSubscription?.cancel();
    _profileSubscription = null;
    _profile = null;
    _userId = null;
    _email = null;
    if (_auth != null) {
      await _auth.signOut();
    }
    notifyListeners();
  }

  Future<void> _submit(Future<void> Function() action) async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
    } on FirebaseAuthException catch (error) {
      _errorMessage = error.message ?? 'Authentication failed.';
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> _handleAuthState(User? user) async {
    _firebaseUser = user;
    _userId = user?.uid;
    _email = user?.email;
    await _profileSubscription?.cancel();
    _profileSubscription = null;
    _profile = null;

    if (user == null) {
      _isInitializing = false;
      notifyListeners();
      return;
    }

    _profileSubscription = _firestore!
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((snapshot) {
          if (snapshot.exists) {
            _profile = AppUserProfile.fromMap(snapshot.data()!);
          }
          _isInitializing = false;
          notifyListeners();
        });
  }

  Future<void> _saveProfile({
    required String uid,
    required String email,
    required String displayName,
    required String deviceName,
    required bool merge,
  }) {
    final profile = AppUserProfile(
      uid: uid,
      email: email,
      displayName: displayName,
      deviceName: deviceName,
    );
    return _firestore!
        .collection('users')
        .doc(uid)
        .set(profile.toMap(), SetOptions(merge: merge));
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    super.dispose();
  }
}
