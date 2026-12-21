import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/preferences_provider.dart';

/// Знакомит пользователя с основными возможностями WASTELESS.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int page = 0;
  static const titles = [
    'Waste Less, Live Better.',
    'Give Things a Second Life.',
    'Every Action Matters.',
  ];
  static const descriptions = [
    'Get practical guidance for choosing what to do with everyday household items.',
    'Explore simple projects that turn common items into something useful again.',
    'Record reuse and recycling actions, complete challenges, and earn Eco Points.',
  ];

  /// Сохраняет завершение знакомства и открывает главный экран.
  Future<void> finish() async {
    await ref.read(preferencesProvider).setBool('onboardingDone', true);
    if (mounted) context.go('/auth');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              [Icons.eco, Icons.recycling, Icons.stars][page],
              size: 96,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              titles[page],
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 16),
            Text('Step ${page + 1} of ${titles.length}'),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: (page + 1) / titles.length),
            const SizedBox(height: 16),
            Text(
              descriptions[page],
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                if (page == titles.length - 1) {
                  finish();
                } else {
                  setState(() => page++);
                }
              },
              child: Text(page == titles.length - 1 ? 'Get started' : 'Next'),
            ),
            TextButton(onPressed: finish, child: const Text('Skip')),
          ],
        ),
      ),
    ),
  );
}
