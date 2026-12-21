import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/models/waste_data.dart';
import '../../../shared/providers/waste_provider.dart';

/// Данные одной идеи: материал, фото, описание и шаги проекта.
class Idea {
  const Idea(
    this.id,
    this.title,
    this.category,
    this.minutes,
    this.description,
    this.materials,
    this.steps, {
    required this.imageAsset,
  });
  final String id, title, category, description, materials;
  final int minutes;
  final List<String> steps;
  final String imageAsset;
}

const ideas = [
  Idea(
    'planter',
    'Bottle planter',
    'Plastic',
    25,
    'Turn a clean bottle into a small plant pot.',
    'Clean bottle, soil, plant, scissors',
    [
      'Cut the bottle to the desired height with suitable scissors.',
      'Make drainage holes in the base.',
      'Add soil and plant.',
    ],
    imageAsset: 'assets/images/bottle_planter.jpg',
  ),
  Idea(
    'jar',
    'Glass jar organizer',
    'Glass',
    15,
    'Keep small dry objects in a clean jar.',
    'Clean jar, label, pen',
    [
      'Wash and dry the jar.',
      'Write a label for its contents.',
      'Fill with small dry items.',
    ],
    imageAsset: 'assets/images/jar_organizer.jpg',
  ),
  Idea(
    'cloth',
    'Reusable cleaning cloths',
    'Textile',
    20,
    'Give an old cotton shirt another use.',
    'Old cotton shirt, fabric scissors',
    [
      'Wash and dry the shirt.',
      'Cut the fabric into squares.',
      'Wash the cloths after use.',
    ],
    imageAsset: 'assets/images/cleaning_cloths.jpg',
  ),
  Idea(
    'tray',
    'Cardboard desk tray',
    'Paper',
    30,
    'Organize stationery with a sturdy box.',
    'Cardboard box, tape, scissors',
    [
      'Trim the box into a shallow tray.',
      'Cover rough edges with tape.',
      'Place stationery inside.',
    ],
    imageAsset: 'assets/images/cardboard_tray.jpg',
  ),
];

/// Показывает проекты повторного использования с поиском и фильтрами.
class IdeasPage extends ConsumerStatefulWidget {
  const IdeasPage({
    super.key,
    this.initialCategory,
    this.initialCompleted = false,
    this.initialFavoritesOnly = false,
  });
  final String? initialCategory;
  final bool initialCompleted;
  final bool initialFavoritesOnly;
  @override
  ConsumerState<IdeasPage> createState() => _IdeasPageState();
}

class _IdeasPageState extends ConsumerState<IdeasPage> {
  String query = '', category = 'All';
  bool favoritesOnly = false;
  late bool showingCompleted;

  @override
  void initState() {
    super.initState();
    showingCompleted = widget.initialCompleted;
    favoritesOnly = widget.initialFavoritesOnly;
    if (widget.initialCategory != null &&
        [
          'Plastic',
          'Glass',
          'Textile',
          'Paper',
        ].contains(widget.initialCategory)) {
      category = widget.initialCategory!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(wasteProvider);
    final favorites = data.favorites;
    final visible = ideas.where(
      (i) =>
          data.completedIdeas.contains(i.id) == showingCompleted &&
          (category == 'All' || i.category == category) &&
          (!favoritesOnly || favorites.contains(i.id)) &&
          i.title.toLowerCase().contains(query.toLowerCase()),
    );
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PageHeading(
            'Second Life',
            'Creative projects for everyday objects.',
          ),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: false,
                icon: Icon(Icons.explore_outlined),
                label: Text('Ideas'),
              ),
              ButtonSegment(
                value: true,
                icon: Icon(Icons.task_alt),
                label: Text('Completed'),
              ),
            ],
            selected: {showingCompleted},
            onSelectionChanged: (value) =>
                setState(() => showingCompleted = value.first),
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search ideas',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => query = v),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('Favorites'),
                selected: favoritesOnly,
                onSelected: (v) => setState(() => favoritesOnly = v),
              ),
              for (final c in ['All', 'Plastic', 'Glass', 'Textile', 'Paper'])
                ChoiceChip(
                  label: Text(c),
                  selected: category == c,
                  onSelected: (_) => setState(() => category = c),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            Text(
              showingCompleted
                  ? 'Your completed projects will appear here.'
                  : favoritesOnly
                  ? 'No saved ideas yet. Tap the heart on an idea to save it here.'
                  : 'No matching ideas. Try another filter.',
            ),
          for (final i in visible)
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/ideas/${i.id}'),
                child: Row(
                  children: [
                    Image.asset(
                      i.imageAsset,
                      width: 104,
                      height: 104,
                      fit: BoxFit.cover,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              i.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              showingCompleted
                                  ? 'Completed · ${i.category}'
                                  : 'Easy · ${i.minutes} min · ${i.category}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: favorites.contains(i.id)
                          ? 'Remove from favorites'
                          : 'Save to favorites',
                      onPressed: () async {
                        try {
                          await ref.read(wasteProvider.notifier).favorite(i.id);
                        } catch (_) {
                          if (context.mounted) {
                            showMessage(
                              context,
                              'Could not save favorite. Try again.',
                            );
                          }
                        }
                      },
                      icon: Icon(
                        favorites.contains(i.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: favorites.contains(i.id)
                            ? Theme.of(context).colorScheme.error
                            : null,
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.push('/guide'),
            icon: const Icon(Icons.menu_book),
            label: const Text('Recycling guide'),
          ),
          OutlinedButton.icon(
            onPressed: () => context.push('/map'),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Recycling map'),
          ),
        ],
      ),
    );
  }
}

/// Показывает подробности проекта, избранное и отметку о завершении.
class IdeaDetailPage extends ConsumerWidget {
  const IdeaDetailPage({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ideas.where((i) => i.id == id);
    if (matches.isEmpty) {
      return const Scaffold(body: Center(child: Text('Idea not found')));
    }
    final idea = matches.first;
    final data = ref.watch(wasteProvider);
    final favorite = data.favorites.contains(id);
    final completed = data.completedIdeas.contains(id);
    return Scaffold(
      appBar: AppBar(title: const Text('Project details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              idea.imageAsset,
              height: 230,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 20),
          PageHeading(idea.title, idea.description),
          Text(
            'Easy · ${idea.minutes} minutes',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          Text('Materials', style: Theme.of(context).textTheme.titleLarge),
          Text(idea.materials),
          const SizedBox(height: 20),
          Text('Steps', style: Theme.of(context).textTheme.titleLarge),
          for (int n = 0; n < idea.steps.length; n++)
            ListTile(
              leading: CircleAvatar(child: Text('${n + 1}')),
              title: Text(idea.steps[n]),
            ),
          OutlinedButton.icon(
            onPressed: () async {
              try {
                await ref.read(wasteProvider.notifier).favorite(id);
              } catch (_) {
                if (context.mounted) {
                  showMessage(context, 'Could not save favorite. Try again.');
                }
              }
            },
            icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
            label: Text(favorite ? 'Remove favorite' : 'Save favorite'),
          ),
          FilledButton(
            onPressed: completed
                ? null
                : () async {
                    final now = DateTime.now();
                    final store = ref.read(wasteProvider.notifier);
                    await store.completeIdea(id);
                    await store.add(
                      WasteRecord(
                        id: now.microsecondsSinceEpoch.toString(),
                        name: idea.title,
                        category: idea.category,
                        action: 'Reuse',
                        date: now,
                      ),
                    );
                    if (context.mounted) {
                      showMessage(context, 'Project marked completed');
                      context.go('/ideas?completed=true');
                    }
                  },
            child: Text(completed ? 'Completed' : 'Mark complete'),
          ),
        ],
      ),
    );
  }
}
