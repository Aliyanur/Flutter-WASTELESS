import 'dart:io';
import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/models/waste_data.dart';
import '../../../shared/providers/waste_provider.dart';
import '../../scanner/presentation/scanner_page.dart';

class ResultPage extends ConsumerStatefulWidget {
  const ResultPage({super.key, required this.draft});
  final ScanDraft draft;
  @override
  ConsumerState<ResultPage> createState() => _ResultPageState();
}

String _recommendedAction(String category) => switch (category) {
  'Textile' => 'Reuse',
  'Electronics' || 'Other' => 'Dispose',
  _ => 'Recycle',
};

/// Показывает результат распознавания и сохраняет действие в историю.
class _ResultPageState extends ConsumerState<ResultPage> {
  late String action = _recommendedAction(widget.draft.category);
  late String category = widget.draft.category;
  bool saving = false;
  bool editingMaterial = false;
  late final TextEditingController name = TextEditingController(
    text: widget.draft.detectedAs ?? '${widget.draft.category} item',
  );
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  /// Копирует фото в папку приложения и добавляет запись в локальную историю.
  Future<void> save() async {
    if (saving || name.text.trim().isEmpty) return;
    setState(() => saving = true);
    try {
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      String? image;
      if (widget.draft.image != null) {
        final directory = await getApplicationDocumentsDirectory();
        image = '${directory.path}/waste_$id.jpg';
        await File(widget.draft.image!).copy(image);
      }
      await ref
          .read(wasteProvider.notifier)
          .add(
            WasteRecord(
              id: id,
              name: name.text.trim(),
              category: category,
              action: action,
              date: DateTime.now(),
              image: image,
            ),
          );
      if (mounted) {
        showMessage(context, 'Action saved to history');
        context.pop();
      }
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Could not save this action. Please try again.');
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Waste result')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (widget.draft.image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.file(
              File(widget.draft.image!),
              height: 170,
              fit: BoxFit.cover,
            ),
          )
        else
          Icon(
            categoryIcon(widget.draft.category),
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
        if (widget.draft.detectedAs != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Photo looks like: ${widget.draft.detectedAs}'),
          ),
        const SizedBox(height: 16),
        TextField(
          controller: name,
          decoration: const InputDecoration(labelText: 'Item name'),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                leading: Icon(categoryIcon(category), size: 30),
                title: Text('Detected material · $category'),
                subtitle: const Text('You can correct the scan result.'),
                trailing: IconButton(
                  tooltip: editingMaterial ? 'Close' : 'Change material',
                  onPressed: () =>
                      setState(() => editingMaterial = !editingMaterial),
                  icon: Icon(
                    editingMaterial ? Icons.close : Icons.edit_outlined,
                  ),
                ),
              ),
              if (editingMaterial)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final material in categories)
                        ChoiceChip(
                          avatar: Icon(categoryIcon(material), size: 18),
                          label: Text(material),
                          selected: category == material,
                          onSelected: (_) {
                            final oldDefault = '$category item';
                            final oldAction = _recommendedAction(category);
                            setState(() {
                              category = material;
                              if (action == oldAction) {
                                action = _recommendedAction(material);
                              }
                              if (name.text == oldDefault) {
                                name.text = '$material item';
                              }
                            });
                          },
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Recommended next step',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                action == 'Reuse'
                    ? Icons.replay
                    : action == 'Recycle'
                    ? Icons.recycling
                    : Icons.location_on_outlined,
              ),
            ),
            title: Text(action),
            subtitle: Text(switch (category) {
              'Plastic' =>
                'Empty and rinse the container. Check whether this plastic type is accepted locally.',
              'Paper' =>
                'Keep paper clean and dry. Flatten cardboard before collection.',
              'Glass' =>
                'Use a bottle and jar collection point. Keep ceramics and mirrors separate.',
              'Metal' =>
                'Empty cans and check local rules for foil and small metal items.',
              'Organic' =>
                'Use your local food waste or compost collection if available.',
              'Textile' =>
                'Donate clean wearable clothes or turn worn cotton into cleaning cloths.',
              'Electronics' =>
                'Take electronics to a designated e-waste point. Do not put batteries in household bins.',
              _ =>
                'Check the local guide before disposing. Reuse the item if it is still safe and useful.',
            }),
            isThreeLine: true,
          ),
        ),
        FilledButton.icon(
          onPressed: () => context.push(
            action == 'Reuse' ? '/ideas' : '/guide',
            extra: category == 'Other' ? null : category,
          ),
          icon: Icon(
            action == 'Reuse'
                ? Icons.lightbulb_outline
                : action == 'Recycle'
                ? Icons.recycling
                : Icons.health_and_safety_outlined,
          ),
          label: Text(
            action == 'Reuse'
                ? 'Find a reuse idea'
                : action == 'Recycle'
                ? 'Show sorting instructions'
                : 'Show safe disposal advice',
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: saving ? null : save,
          child: Text(saving ? 'Saving…' : 'Save action'),
        ),
      ],
    ),
  );
}
