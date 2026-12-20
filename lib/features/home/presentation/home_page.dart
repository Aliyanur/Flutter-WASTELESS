import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/eco_art.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/providers/waste_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(wasteProvider);
    final now = DateTime.now();
    final week = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final weekly = data.records.where((r) => !r.date.isBefore(week)).length;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WASTELESS',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      'Hello, ${data.name}',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Profile',
                onPressed: () => context.go('/profile'),
                icon: const Icon(Icons.person_outline),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              avatar: const Icon(Icons.stars, color: AppColors.forest),
              backgroundColor: AppColors.lime,
              label: Text(
                '${data.points} Eco Points',
                style: const TextStyle(color: AppColors.dark),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.forest,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SMART SCANNER',
                  style: TextStyle(
                    color: AppColors.lime,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Give it another life.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const EcoArt(),
                  ],
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    foregroundColor: AppColors.dark,
                  ),
                  onPressed: () => context.go('/scanner'),
                  icon: const Icon(Icons.center_focus_strong),
                  label: const Text('Scan your waste'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline, color: AppColors.forest),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Daily tip · Empty containers and check what your local collector accepts.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Weekly progress',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Card(
            child: ListTile(
              title: Text('$weekly actions this week'),
              subtitle: const Text('View your activity chart'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/impact'),
            ),
          ),
          const SizedBox(height: 16),
          Text('Explore more', style: Theme.of(context).textTheme.titleLarge),
          FeatureTile(
            icon: Icons.menu_book_outlined,
            title: 'Recycling guide',
            subtitle: 'Check how to prepare each material',
            onTap: () => context.push('/guide'),
          ),
          FeatureTile(
            icon: Icons.eco_outlined,
            title: 'Second Life ideas',
            subtitle: 'Creative reuse projects',
            onTap: () => context.go('/ideas'),
          ),
          FeatureTile(
            icon: Icons.flag_outlined,
            title: 'Challenges',
            subtitle: 'Practical steps and Eco Points',
            onTap: () => context.go('/challenges'),
          ),
          FeatureTile(
            icon: Icons.map_outlined,
            title: 'Collection map',
            subtitle: 'Find nearby recycling points',
            onTap: () => context.push('/map'),
          ),
          const SizedBox(height: 12),
          Text(
            'Recent activity',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (data.records.isEmpty)
            const Text('Your saved actions will appear here.')
          else
            for (final r in data.records.take(3))
              FeatureTile(
                icon: Icons.history,
                title: r.name,
                subtitle: '${r.action} · +${r.points} points',
                onTap: () => context.push('/history'),
              ),
          TextButton(
            onPressed: () => context.push('/history'),
            child: const Text('View history'),
          ),
        ],
      ),
    );
  }
}
