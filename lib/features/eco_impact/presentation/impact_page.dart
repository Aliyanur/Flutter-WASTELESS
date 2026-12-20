import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/providers/waste_provider.dart';

class ImpactPage extends ConsumerStatefulWidget {
  const ImpactPage({super.key});
  @override
  ConsumerState<ImpactPage> createState() => _ImpactPageState();
}

class _ImpactPageState extends ConsumerState<ImpactPage> {
  bool monthly = false;
  @override
  Widget build(BuildContext context) {
    final data = ref.watch(wasteProvider);
    final now = DateTime.now();
    final start = monthly
        ? DateTime(now.year, now.month, 1)
        : DateTime(
            now.year,
            now.month,
            now.day,
          ).subtract(Duration(days: now.weekday - 1));
    final end = monthly
        ? DateTime(now.year, now.month + 1, 1)
        : start.add(const Duration(days: 7));
    final records = data.records
        .where((r) => !r.date.isBefore(start) && r.date.isBefore(end))
        .toList();
    final count = monthly ? DateTime(now.year, now.month + 1, 0).day : 7;
    final buckets = List<int>.filled(count, 0);
    for (final record in records) {
      final index = DateTime(
        record.date.year,
        record.date.month,
        record.date.day,
      ).difference(start).inDays;
      if (index >= 0 && index < count) buckets[index]++;
    }
    final maximum = buckets.fold<int>(1, (a, b) => b > a ? b : a);
    return Scaffold(
      appBar: AppBar(title: const Text('Eco Impact')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PageHeading(
            'Your impact',
            'Progress calculated from your saved actions.',
          ),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Week')),
              ButtonSegment(value: true, label: Text('Month')),
            ],
            selected: {monthly},
            onSelectionChanged: (s) => setState(() => monthly = s.first),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in {
                'Reused': data.records.where((r) => r.action == 'Reuse').length,
                'Recycled': data.records
                    .where((r) => r.action == 'Recycle')
                    .length,
                'Eco Points': data.points,
                'Challenges': data.rewards.length,
              }.entries)
                SizedBox(
                  width: 145,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.value}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Text(entry.key),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Actions this ${monthly ? 'month' : 'week'}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 170,
                child: BarChart(
                  BarChartData(
                    maxY: maximum.toDouble() + 1,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    barGroups: [
                      for (int i = 0; i < buckets.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: buckets[i].toDouble(),
                              color: AppColors.forest,
                              width: monthly ? 5 : 18,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Text('${records.length} actions in this period'),
          const Text(
            'Each bar represents one day. Points are game rewards, not measured CO₂ savings.',
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.push('/history'),
            icon: const Icon(Icons.history),
            label: const Text('View history'),
          ),
        ],
      ),
    );
  }
}
