import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/providers/waste_provider.dart';
import '../../reuse_ideas/presentation/ideas_page.dart';

/// Отдельная страница избранного, открываемая из профиля.
class SavedIdeasPage extends ConsumerWidget {
  const SavedIdeasPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(wasteProvider).favorites;
    final saved = ideas.where((idea) => favorites.contains(idea.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved ideas')),
      body: saved.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_border, size: 52),
                    SizedBox(height: 12),
                    Text('No saved ideas yet. Add one from Explore.'),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const PageHeading(
                  'Your inspiration shelf',
                  'Ideas you saved for later.',
                ),
                for (final idea in saved)
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.only(left: 10, right: 4),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          idea.imageAsset,
                          width: 58,
                          height: 58,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(idea.title),
                      subtitle: Text('${idea.category} · ${idea.minutes} min'),
                      onTap: () => context.push('/ideas/${idea.id}'),
                      trailing: IconButton(
                        tooltip: 'Remove from favorites',
                        onPressed: () =>
                            ref.read(wasteProvider.notifier).favorite(idea.id),
                        icon: const Icon(Icons.favorite, color: Colors.red),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Показывает записи профиля, отфильтрованные по выбранному действию.
class ProfileActivityPage extends ConsumerWidget {
  const ProfileActivityPage({super.key, required this.kind});
  final String kind;

  String get title => switch (kind) {
    'reuse' => 'Items reused',
    'recycle' => 'Items recycled',
    _ => 'Items tracked',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(wasteProvider).records;
    final records = all
        .where(
          (record) => kind == 'tracked' || record.action.toLowerCase() == kind,
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: records.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      kind == 'reuse'
                          ? Icons.replay_outlined
                          : kind == 'recycle'
                          ? Icons.recycling_outlined
                          : Icons.inventory_2_outlined,
                      size: 52,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No ${kind == 'tracked' ? 'items' : '$kind actions'} yet.',
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PageHeading(
                  title,
                  '${records.length} saved ${records.length == 1 ? 'action' : 'actions'} from your WASTELESS activity.',
                ),
                for (final record in records)
                  Card(
                    child: ListTile(
                      leading:
                          record.image != null &&
                              File(record.image!).existsSync()
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                File(record.image!),
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            )
                          : CircleAvatar(
                              child: Icon(categoryIcon(record.category)),
                            ),
                      title: Text(record.name),
                      subtitle: Text(
                        '${record.category} · ${record.date.toLocal().toString().split(' ').first}',
                      ),
                      trailing: Text('+${record.points}'),
                    ),
                  ),
              ],
            ),
    );
  }
}
