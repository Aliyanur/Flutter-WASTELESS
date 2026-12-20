import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/models/waste_data.dart';
import '../../../shared/providers/waste_provider.dart';

class Idea {
  const Idea(
    this.id,
    this.title,
    this.category,
    this.minutes,
    this.description,
    this.materials,
    this.steps,
  );
  final String id, title, category, description, materials;
  final int minutes;
  final List<String> steps;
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
  ),
];

class IdeasPage extends ConsumerStatefulWidget {
  const IdeasPage({super.key});
  @override
  ConsumerState<IdeasPage> createState() => _IdeasPageState();
}

class _IdeasPageState extends ConsumerState<IdeasPage> {
  String query = '', category = 'All';
  bool favoritesOnly = false;
  @override
  Widget build(BuildContext context) {
    final favorites = ref.watch(wasteProvider).favorites;
    final visible = ideas.where(
      (i) =>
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
            const Text('No matching ideas. Try another filter.'),
          for (final i in visible)
            FeatureTile(
              icon: categoryIcon(i.category),
              title: i.title,
              subtitle: 'Easy · ${i.minutes} min · ${i.category}',
              onTap: () => context.push('/ideas/${i.id}'),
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
    final favorite = ref.watch(wasteProvider).favorites.contains(id);
    return Scaffold(
      appBar: AppBar(title: const Text('Project details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 170,
            decoration: BoxDecoration(
              color: const Color(0xFFC7F36B),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              categoryIcon(idea.category),
              size: 85,
              color: const Color(0xFF176B4D),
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
            onPressed: () => ref.read(wasteProvider.notifier).favorite(id),
            icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
            label: Text(favorite ? 'Remove favorite' : 'Save favorite'),
          ),
          FilledButton(
            onPressed: () async {
              final now = DateTime.now();
              await ref
                  .read(wasteProvider.notifier)
                  .add(
                    WasteRecord(
                      id: now.microsecondsSinceEpoch.toString(),
                      name: idea.title,
                      category: idea.category,
                      action: 'Reuse',
                      date: now,
                    ),
                  );
              if (context.mounted) {
                showMessage(context, 'Project added to history');
                context.go('/home');
              }
            },
            child: const Text('Mark complete'),
          ),
        ],
      ),
    );
  }
}
