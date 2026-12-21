import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/page_parts.dart';

const guideNotes = {
  'Plastic':
      'Empty and rinse containers. Check resin types accepted locally. Plastic films often need separate collection.',
  'Paper':
      'Keep clean paper and cardboard dry. Food stained or coated paper may be rejected.',
  'Glass':
      'Check whether bottles and jars are accepted. Ceramics, mirrors and drinking glasses often require separate disposal.',
  'Metal':
      'Empty metal cans and check local acceptance for foil. Keep sharp edges covered during transport.',
  'Organic':
      'Separate food scraps for a local compost service if available. Check its rules for meat and compostable packaging.',
  'Textile':
      'Donate clean wearable clothing. Ask textile collectors about damaged fabrics.',
  'Electronics':
      'Use a designated electronics collection service. Remove batteries only when designed to be removable.',
  'Batteries':
      'Use a designated battery collection point. Keep loose terminals separated and ask the collector about damaged batteries.',
};

/// Показывает правила подготовки и сортировки разных материалов.
class GuidePage extends StatefulWidget {
  const GuidePage({super.key, this.initialCategory});
  final String? initialCategory;
  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  String query = '';
  @override
  void initState() {
    super.initState();
    query = widget.initialCategory ?? '';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Recycling guide')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageHeading(
          'Sorting guide',
          'Rules vary by location. Confirm acceptance with your local collector.',
        ),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search materials',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => query = v.toLowerCase()),
        ),
        for (final entry in guideNotes.entries.where(
          (e) => e.key.toLowerCase().contains(query),
        ))
          Card(
            child: ExpansionTile(
              initiallyExpanded: widget.initialCategory == entry.key,
              leading: Icon(categoryIcon(entry.key)),
              title: Text(entry.key),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(entry.value),
                ),
              ],
            ),
          ),
        if (!guideNotes.keys.any((k) => k.toLowerCase().contains(query)))
          const Text('No materials found.'),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => context.push('/map'),
          icon: const Icon(Icons.map_outlined),
          label: const Text('Find collection points'),
        ),
      ],
    ),
  );
}
