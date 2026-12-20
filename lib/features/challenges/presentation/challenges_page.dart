import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/providers/waste_provider.dart';

class ChallengesPage extends ConsumerWidget {
  const ChallengesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final day = '${now.year}-${now.month}-${now.day}';
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final tasks = [
      ('Reuse one container', 'Daily', 20, 'daily-$day'),
      (
        'Sort five paper items',
        'Weekly',
        50,
        'weekly-${monday.toIso8601String()}',
      ),
    ];
    final rewards = ref.watch(wasteProvider).rewards;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PageHeading(
            'Challenges',
            'Complete small habits and earn Eco Points.',
          ),
          for (final task in tasks)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${task.$2} · +${task.$3} points'),
                    Text(
                      task.$1,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: rewards.containsKey(task.$4) ? 1 : 0,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: rewards.containsKey(task.$4)
                          ? null
                          : () async {
                              await ref
                                  .read(wasteProvider.notifier)
                                  .reward(task.$4, task.$3);
                              if (context.mounted) {
                                showMessage(context, 'Challenge completed');
                              }
                            },
                      child: Text(
                        rewards.containsKey(task.$4)
                            ? 'Completed'
                            : 'Mark complete',
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
