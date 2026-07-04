import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_colors.dart';
import 'firebase_providers.dart';

/// Handles sign-in / sign-up and bootstraps the user document on first login.
class AuthService {
  AuthService(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user?.updateDisplayName(name.trim());
    await _bootstrapUser(cred.user!, name.trim());
  }

  /// Quick anonymous login for trying the app without an account.
  Future<void> signInAnonymously() async {
    final cred = await _auth.signInAnonymously();
    await _bootstrapUser(cred.user!, 'Guest');
  }

  Future<void> signOut() => _auth.signOut();

  User? get currentUser => _auth.currentUser;

  /// Deletes the Firebase Auth user. May throw a FirebaseAuthException with
  /// code 'requires-recent-login' if the session is too old.
  Future<void> deleteAccount() => _auth.currentUser!.delete();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Creates the user doc + default categories if they don't exist yet.
  Future<void> _bootstrapUser(User user, String name) async {
    final userRef = _db.collection('users').doc(user.uid);
    final snap = await userRef.get();
    if (snap.exists) return;

    await userRef.set({
      'name': name,
      'email': user.email ?? '',
      'createdAt': FieldValue.serverTimestamp(),
      'timezone': DateTime.now().timeZoneName,
      'currentStreak': 0,
      'longestStreak': 0,
      'lastCompletedDate': null,
      'settings': const {
        'themeMode': 'system',
        'reminderLeadMinutes': 15,
        'morningBriefingTime': '07:30',
        'motivationEnabled': true,
        'morningBriefingEnabled': true,
        'remindersEnabled': true,
      },
    });

    final batch = _db.batch();
    AppColors.defaultCategoryColors.forEach((catName, hex) {
      final ref = userRef.collection('categories').doc();
      batch.set(ref, {
        'name': catName,
        'colorHex': hex,
        'icon': 'label_rounded',
        'isDefault': true,
      });
    });
    await batch.commit();
  }
}

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  ),
);
