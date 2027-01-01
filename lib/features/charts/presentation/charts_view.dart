import 'package:flutter/material.dart';
import 'package:kuber/features/charts/presentation/chart_samples.dart';
import 'package:shadcn_chart/shadcn_chart.dart';

/// Showcase of the bundled shadcn charts with made-up amounts.
///
/// Each tab keeps one WebView and sends it new data when a variant is picked,
/// because a WebView per variant would be slow.
class ChartsView extends StatefulWidget {
  const ChartsView({super.key});

  @override
  State<ChartsView> createState() => _ChartsViewState();
}

class _ChartsViewState extends State<ChartsView> {
  final _selected = List.filled(chartFamilies.length, 0);
  int _seed = 1;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: chartFamilies.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Charts'),
          actions: [
            IconButton(
              onPressed: () => setState(() => _seed++),
              icon: const Icon(Icons.shuffle),
              tooltip: 'New sample data',
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final family in chartFamilies) Tab(text: family.name)],
          ),
        ),
        body: TabBarView(
          children: [
            for (final (index, family) in chartFamilies.indexed)
              _FamilyPage(
                family: family,
                selected: _selected[index],
                seed: _seed,
                onSelected:
                    (sample) => setState(() => _selected[index] = sample),
              ),
          ],
        ),
      ),
    );
  }
}

class _FamilyPage extends StatelessWidget {
  const _FamilyPage({
    required this.family,
    required this.selected,
    required this.seed,
    required this.onSelected,
  });

  final ChartFamily family;
  final int selected;
  final int seed;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 400,
          child: ShadcnChartView(
            data: family.samples[selected].build(SampleNumbers(seed)),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (index, sample) in family.samples.indexed)
              ChoiceChip(
                label: Text(sample.name),
                showCheckmark: false,
                selected: index == selected,
                onSelected: (_) => onSelected(index),
              ),
          ],
        ),
      ],
    );
  }
}
