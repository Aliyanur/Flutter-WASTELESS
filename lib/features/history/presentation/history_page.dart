import 'dart:io';
import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/models/waste_data.dart';
import '../../../shared/providers/waste_provider.dart';

/// Ищет, сортирует, показывает и удаляет сохранённые действия пользователя.
class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});
  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  String query = '', filter = 'All';
  bool newest = true;

  /// Показывает сведения о записи и позволяет удалить её вместе с фото.
  Future<void> detail(WasteRecord record) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(record.name),
        content: Text(
          '${record.category} · ${record.action}\n${record.date.toLocal()}\n+${record.points} Eco Points',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete this record?'),
                  content: const Text('Its points will also be removed.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirmed != true || !context.mounted) return;
              await ref.read(wasteProvider.notifier).remove(record.id);
              if (context.mounted) Navigator.pop(context);
              if (record.image != null) {
                final file = File(record.image!);
                if (await file.exists()) await file.delete();
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final records =
        ref
            .watch(wasteProvider)
            .records
            .where(
              (r) =>
                  (filter == 'All' || r.action == filter) &&
                  '${r.name} ${r.category}'.toLowerCase().contains(query),
            )
            .toList()
          ..sort(
            (a, b) =>
                newest ? b.date.compareTo(a.date) : a.date.compareTo(b.date),
          );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waste history'),
        actions: [
          IconButton(
            tooltip: 'Change sort order',
            onPressed: () => setState(() => newest = !newest),
            icon: const Icon(Icons.sort),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search history',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => query = v.toLowerCase()),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final f in ['All', ...actions])
                ChoiceChip(
                  label: Text(f),
                  selected: filter == f,
                  onSelected: (_) => setState(() => filter = f),
                ),
            ],
          ),
          if (records.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No matching actions yet.'),
            ),
          for (final r in records)
            Card(
              child: ListTile(
                leading: r.image != null && File(r.image!).existsSync()
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(r.image!),
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Icon(categoryIcon(r.category)),
                title: Text(r.name),
                subtitle: Text(
                  '${r.action} · ${r.date.toLocal().toString().split(' ').first}',
                ),
                trailing: Text('+ ${r.points}'),
                onTap: () => detail(r),
              ),
            ),
        ],
      ),
    );
  }
}
