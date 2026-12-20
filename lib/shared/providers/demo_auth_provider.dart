import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'preferences_provider.dart';

/// Local demonstration identity only. This deliberately stores no password and
/// does not provide account security or verify an identity.
class DemoUser {
  const DemoUser({required this.email, required this.displayName});

  final String email;
  final String displayName;
}

final demoAuthProvider = NotifierProvider<DemoAuthStore, DemoUser?>(
  DemoAuthStore.new,
);

class DemoAuthStore extends Notifier<DemoUser?> {
  static const _signedInKey = 'demoSignedIn';
  static const _emailKey = 'demoEmail';
  static const _nameKey = 'demoName';

  @override
  DemoUser? build() {
    final preferences = ref.watch(preferencesProvider);
    if (preferences.getBool(_signedInKey) != true) return null;

    final email = preferences.getString(_emailKey);
    if (email == null || email.isEmpty) return null;
    return DemoUser(
      email: email,
      displayName: preferences.getString(_nameKey) ?? _nameFromEmail(email),
    );
  }

  Future<DemoUser> register({required String name, required String email}) =>
      _startSession(DemoUser(email: email.trim(), displayName: name.trim()));

  /// Starts a local demo session. There is no password verification because
  /// no account backend is configured; the UI labels this behavior explicitly.
  Future<DemoUser> signIn({required String email}) {
    final normalizedEmail = email.trim();
    final preferences = ref.read(preferencesProvider);
    final sameProfile =
        preferences.getString(_emailKey)?.toLowerCase() ==
        normalizedEmail.toLowerCase();
    return _startSession(
      DemoUser(
        email: normalizedEmail,
        displayName: sameProfile
            ? preferences.getString(_nameKey) ?? _nameFromEmail(normalizedEmail)
            : _nameFromEmail(normalizedEmail),
      ),
    );
  }

  Future<DemoUser> _startSession(DemoUser user) async {
    final preferences = ref.read(preferencesProvider);
    final emailSaved = await preferences.setString(_emailKey, user.email);
    final nameSaved = await preferences.setString(_nameKey, user.displayName);
    final sessionSaved = await preferences.setBool(_signedInKey, true);
    if (!emailSaved || !nameSaved || !sessionSaved) {
      throw StateError('Could not save the local demo profile.');
    }
    state = user;
    return user;
  }

  Future<void> signOut() async {
    final saved = await ref
        .read(preferencesProvider)
        .setBool(_signedInKey, false);
    if (!saved) throw StateError('Could not end the local demo session.');
    state = null;
  }

  Future<void> rename(String name) async {
    final current = state;
    if (current == null) return;
    final normalized = name.trim();
    if (normalized.isEmpty) return;
    final saved = await ref
        .read(preferencesProvider)
        .setString(_nameKey, normalized);
    if (!saved) throw StateError('Could not save the local display name.');
    state = DemoUser(email: current.email, displayName: normalized);
  }

  static String _nameFromEmail(String email) {
    final prefix = email.split('@').first.trim();
    if (prefix.isEmpty) return 'Eco explorer';
    final words = prefix.replaceAll(RegExp(r'[._-]+'), ' ').split(' ');
    return words
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
