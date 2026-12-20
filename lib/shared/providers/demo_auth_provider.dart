import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Firebase email/password account state for the signed-in user.
final demoAuthProvider = NotifierProvider<DemoAuthStore, DemoUser?>(
  DemoAuthStore.new,
);

class DemoUser {
  const DemoUser({required this.email, required this.displayName});

  final String email;
  final String displayName;
}

class DemoAuthStore extends Notifier<DemoUser?> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  DemoUser? build() {
    final subscription = _auth.authStateChanges().listen((user) {
      state = _fromFirebase(user);
    });
    ref.onDispose(subscription.cancel);
    return _fromFirebase(_auth.currentUser);
  }

  Future<DemoUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final normalizedName = name.trim();
    if (normalizedName.isNotEmpty) {
      await credential.user?.updateDisplayName(normalizedName);
      await credential.user?.reload();
    }
    final user = _fromFirebase(_auth.currentUser)!;
    state = user;
    return user;
  }

  Future<DemoUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = _fromFirebase(credential.user)!;
    state = user;
    return user;
  }

  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() async {
    await _auth.signOut();
    state = null;
  }

  Future<void> rename(String name) async {
    final normalized = name.trim();
    if (normalized.isEmpty) return;
    await _auth.currentUser?.updateDisplayName(normalized);
    state = _fromFirebase(_auth.currentUser);
  }

  DemoUser? _fromFirebase(User? user) {
    if (user == null) return null;
    return DemoUser(
      email: user.email ?? '',
      displayName: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : _nameFromEmail(user.email ?? ''),
    );
  }

  String _nameFromEmail(String email) {
    final prefix = email.split('@').first.trim();
    if (prefix.isEmpty) return 'Eco explorer';
    return prefix
        .replaceAll(RegExp(r'[._-]+'), ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
