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

class _ResultPageState extends ConsumerState<ResultPage> {
  String action = 'Reuse';
  late String category = widget.draft.category;
  bool saving = false;
  bool editingMaterial = false;
  late final TextEditingController name = TextEditingController(
    text: '${widget.draft.category} item',
  );
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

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
        context.go('/home');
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
                            setState(() {
                              category = material;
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
        Text('Choose an action', style: Theme.of(context).textTheme.titleLarge),
        RadioGroup<String>(
          groupValue: action,
          onChanged: (v) {
            if (v != null) setState(() => action = v);
          },
          child: Column(
            children: [
              for (final a in actions)
                RadioListTile<String>(
                  value: a,
                  title: Text(a),
                  subtitle: Text(switch (a) {
                    'Reuse' => 'Give this item another purpose.',
                    'Recycle' =>
                      'Prepare it according to local collection rules.',
                    _ => 'Use an appropriate disposal service.',
                  }),
                ),
            ],
          ),
        ),
        Text(
          action == 'Reuse'
              ? 'Browse ideas for a second life.'
              : 'Check the recycling guide and your local collector before disposing of this item.',
        ),
        FilledButton.icon(
          onPressed: () => context.push(
            action == 'Reuse' ? '/ideas' : '/guide',
            extra: action == 'Reuse' ? null : category,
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
