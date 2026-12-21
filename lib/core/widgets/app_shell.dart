import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wasteless/shared/widgets/localized_text.dart';

/// Показывает выбранный экран и нижнюю навигацию по основным разделам.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  static const paths = [
    '/home',
    '/scanner',
    '/ideas',
    '/challenges',
    '/profile',
  ];

  @override
  Widget build(BuildContext context) {
    final index = paths.indexWhere((path) => location.startsWith(path));
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index < 0 ? 0 : index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) => context.go(paths[i]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            label: localize(context, 'Home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.center_focus_strong),
            label: localize(context, 'Scan'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.eco_outlined),
            label: localize(context, 'Explore'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.flag_outlined),
            label: localize(context, 'Challenges'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            label: localize(context, 'Profile'),
          ),
        ],
      ),
    );
  }
}
