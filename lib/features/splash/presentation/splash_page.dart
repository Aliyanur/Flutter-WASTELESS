import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/preferences_provider.dart';

/// Проверяет сохранённое состояние и направляет пользователя дальше.
class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authProvider) != null;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.eco,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              Text(
                'WASTELESS',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text("Don't Throw It Away. Give It Another Life."),
              ),
              FilledButton(
                onPressed: () => context.go(
                  ref.read(preferencesProvider).getBool('onboardingDone') ==
                          true
                      ? (signedIn ? '/home' : '/auth')
                      : '/onboarding',
                ),
                child: const Text('Get started'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
