import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wasteless/app.dart';
import 'package:wasteless/shared/providers/preferences_provider.dart';

void main() {
  testWidgets('Splash opens onboarding for a new user', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [preferencesProvider.overrideWithValue(preferences)],
        child: const WastelessApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('WASTELESS'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Waste Less, Live Better.'), findsOneWidget);
  });
}
