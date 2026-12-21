import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/providers/waste_provider.dart';

class _Challenge {
  const _Challenge({
    required this.title,
    required this.cadence,
    required this.points,
    required this.key,
    required this.description,
    required this.steps,
    required this.icon,
  });

  final String title;
  final String cadence;
  final int points;
  final String key;
  final String description;
  final List<String> steps;
  final IconData icon;
}

/// Раздел ежедневных и недельных заданий с активным и завершённым списком.
class ChallengesPage extends ConsumerStatefulWidget {
  const ChallengesPage({super.key});

  @override
  ConsumerState<ChallengesPage> createState() => _ChallengesPageState();
}

class _ChallengesPageState extends ConsumerState<ChallengesPage> {
  bool showingCompleted = false;
  final Set<String> busyChallenges = {};

  /// Начисляет баллы и переносит задание в завершённые.
  Future<void> complete(_Challenge task) async {
    if (busyChallenges.contains(task.key)) return;
    setState(() => busyChallenges.add(task.key));
    try {
      await ref.read(wasteProvider.notifier).reward(task.key, task.points);
      if (mounted) setState(() => showingCompleted = true);
    } catch (_) {
      if (mounted) showMessage(context, 'Could not save progress. Try again.');
    } finally {
      if (mounted) setState(() => busyChallenges.remove(task.key));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final day = '${now.year}-${now.month}-${now.day}';
    final monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final tasks = <_Challenge>[
      _Challenge(
        title: 'Reuse one container',
        cadence: 'Daily',
        points: 20,
        key: 'daily-$day',
        description:
            'Choose a clean container you already have and use it again.',
        steps: const [
          'Rinse a jar, bottle or food container.',
          'Use it to store food, stationery or small household items.',
          'Log the reuse in Scan or Waste history.',
        ],
        icon: Icons.replay_outlined,
      ),
      _Challenge(
        title: 'Sort food scraps',
        cadence: 'Daily',
        points: 15,
        key: 'daily-food-$day',
        description:
            'Keep food scraps separate so they can be composted where accepted.',
        steps: const [
          'Use a small container for fruit and vegetable scraps.',
          'Keep plastic and other packaging out of it.',
          'Check whether your local service accepts food waste.',
        ],
        icon: Icons.eco_outlined,
      ),
      _Challenge(
        title: 'Sort five paper items',
        cadence: 'Weekly',
        points: 50,
        key: 'weekly-${monday.toIso8601String()}',
        description:
            'Prepare a small batch of clean paper or cardboard for collection.',
        steps: const [
          'Collect five clean paper or cardboard items.',
          'Remove food and plastic wrapping.',
          'Keep the items dry and flatten boxes.',
          'Confirm local collection rules before putting them out.',
        ],
        icon: Icons.description_outlined,
      ),
      _Challenge(
        title: 'Give one item a second life',
        cadence: 'Weekly',
        points: 40,
        key: 'weekly-reuse-${monday.toIso8601String()}',
        description:
            'Repair, donate or creatively reuse one item instead of throwing it away.',
        steps: const [
          'Choose an item that is still safe to use.',
          'Clean it, repair it, donate it or follow a Second Life idea.',
          'Mark the project complete in the ideas section.',
        ],
        icon: Icons.lightbulb_outline,
      ),
    ];
    final rewards = ref.watch(wasteProvider).rewards;
    final visible = tasks
        .where((task) => rewards.containsKey(task.key) == showingCompleted)
        .toList();
    final activeCount = tasks
        .where((task) => !rewards.containsKey(task.key))
        .length;
    final completedCount = tasks.length - activeCount;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PageHeading(
            'Challenges',
            'Follow the steps, complete a small action and collect Eco Points.',
          ),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: false,
                icon: const Icon(Icons.flag_outlined),
                label: Text('${localize(context, 'Active')} ($activeCount)'),
              ),
              ButtonSegment(
                value: true,
                icon: const Icon(Icons.task_alt),
                label: Text(
                  '${localize(context, 'Completed')} ($completedCount)',
                ),
              ),
            ],
            selected: {showingCompleted},
            onSelectionChanged: (values) =>
                setState(() => showingCompleted = values.first),
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(
                      showingCompleted
                          ? Icons.emoji_events_outlined
                          : Icons.spa_outlined,
                      size: 34,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        showingCompleted
                            ? 'Your completed challenges will appear here.'
                            : 'You’re all caught up for this period. Come back for the next challenges.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          for (final task in visible)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                leading: CircleAvatar(
                  child: Icon(
                    rewards.containsKey(task.key) ? Icons.task_alt : task.icon,
                  ),
                ),
                title: Text(task.title),
                subtitle: Text('${task.cadence} · +${task.points} Eco Points'),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(task.description),
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < task.steps.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        radius: 15,
                        child: Text('${i + 1}'),
                      ),
                      title: Text(task.steps[i]),
                    ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed:
                          rewards.containsKey(task.key) ||
                              busyChallenges.contains(task.key)
                          ? null
                          : () => complete(task),
                      icon: busyChallenges.contains(task.key)
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              rewards.containsKey(task.key)
                                  ? Icons.check_circle
                                  : Icons.check,
                            ),
                      label: Text(
                        rewards.containsKey(task.key)
                            ? 'Completed'
                            : 'Complete challenge',
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
