import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wasteless/shared/providers/demo_auth_provider.dart';
import 'package:wasteless/shared/providers/preferences_provider.dart';

void main() {
  test(
    'local demo session persists profile but never stores password',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [preferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);

      final user = await container
          .read(demoAuthProvider.notifier)
          .register(name: 'Nuray', email: 'nuray@example.com');

      expect(user.displayName, 'Nuray');
      expect(container.read(demoAuthProvider)?.email, 'nuray@example.com');
      expect(preferences.getBool('demoSignedIn'), isTrue);
      expect(preferences.getString('demoEmail'), 'nuray@example.com');
      expect(
        preferences.getKeys().any(
          (key) => key.toLowerCase().contains('password'),
        ),
        isFalse,
      );

      await container.read(demoAuthProvider.notifier).signOut();
      expect(container.read(demoAuthProvider), isNull);
      expect(preferences.getBool('demoSignedIn'), isFalse);
    },
  );
}
