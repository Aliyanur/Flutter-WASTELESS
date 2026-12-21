import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/providers/waste_provider.dart';

/// Строит графики активности по сохранённой истории пользователя.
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
    final reuseCount = data.records.where((r) => r.action == 'Reuse').length;
    final recycleCount = data.records
        .where((r) => r.action == 'Recycle')
        .length;
    final disposeCount = data.records
        .where((r) => r.action == 'Dispose')
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Eco Impact')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PageHeading(
            'Your impact',
            'Small everyday choices add up. Track the things you reuse, recycle and keep out of the bin.',
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.forest, Color(0xFF397B5C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YOUR ECO JOURNEY',
                        style: TextStyle(
                          color: AppColors.lime,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Make less waste.\nMake every action count.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 34,
                  backgroundColor: AppColors.lime,
                  child: Icon(
                    Icons.eco_outlined,
                    size: 36,
                    color: AppColors.forest,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 22),
          Text(
            'How you made a difference',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 130,
                    height: 130,
                    child: PieChart(
                      PieChartData(
                        centerSpaceRadius: 30,
                        sectionsSpace: 3,
                        sections: [
                          PieChartSectionData(
                            value:
                                reuseCount == 0 &&
                                    recycleCount == 0 &&
                                    disposeCount == 0
                                ? 1
                                : reuseCount.toDouble(),
                            color: AppColors.forest,
                            radius: 20,
                            title: '',
                          ),
                          PieChartSectionData(
                            value: recycleCount.toDouble(),
                            color: AppColors.fresh,
                            radius: 20,
                            title: '',
                          ),
                          PieChartSectionData(
                            value: disposeCount.toDouble(),
                            color: AppColors.coral,
                            radius: 20,
                            title: '',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ImpactLegend(
                          color: AppColors.forest,
                          label: 'Reused',
                          count: reuseCount,
                        ),
                        _ImpactLegend(
                          color: AppColors.fresh,
                          label: 'Recycled',
                          count: recycleCount,
                        ),
                        _ImpactLegend(
                          color: AppColors.coral,
                          label: 'Disposed safely',
                          count: disposeCount,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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

class _ImpactLegend extends StatelessWidget {
  const _ImpactLegend({
    required this.color,
    required this.label,
    required this.count,
  });
  final Color color;
  final String label;
  final int count;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        CircleAvatar(radius: 5, backgroundColor: color),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
        Text('$count', style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}
