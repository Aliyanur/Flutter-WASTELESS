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
  bool saving = false;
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
              category: widget.draft.category,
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
        Text('Material · ${widget.draft.category}'),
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
        if (action == 'Reuse')
          OutlinedButton(
            onPressed: () => context.push('/ideas'),
            child: const Text('Explore ideas'),
          ),
        if (action != 'Reuse')
          OutlinedButton(
            onPressed: () => context.push('/guide'),
            child: const Text('Open recycling guide'),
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
