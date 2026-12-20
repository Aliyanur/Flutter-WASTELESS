import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wasteless/app.dart';
import 'package:wasteless/shared/providers/preferences_provider.dart';

void main() {
  testWidgets('Splash and onboarding lead to the local demo sign in', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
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
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Your local demo profile'), findsOneWidget);
    expect(find.textContaining('Firebase is not connected'), findsOneWidget);
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -560));
    await tester.pumpAndSettle();
    expect(find.text('Create local profile'), findsOneWidget);
    await tester.ensureVisible(find.text('Create local profile'));
    await tester.tap(find.text('Create local profile'));
    await tester.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Nuray');
    await tester.enterText(fields.at(1), 'nuray@example.com');
    await tester.enterText(fields.at(2), 'demo-pass-123');
    await tester.enterText(fields.at(3), 'different-pass-123');
    await tester.ensureVisible(find.text('Create local profile'));
    await tester.tap(find.text('Create local profile'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);
    await tester.enterText(fields.at(3), 'demo-pass-123');
    await tester.ensureVisible(find.text('Create local profile'));
    await tester.tap(find.text('Create local profile'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Nuray'), findsOneWidget);
  });
}
