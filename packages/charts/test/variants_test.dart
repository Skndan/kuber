import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_chart/shadcn_chart.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const series = [ChartSeries(key: 'spent', label: 'Spent')];
  const data = [
    CategorySeriesPoint(category: 'January', values: {'spent': 10}),
  ];
  const segments = [PieChartSegment(key: 'rent', label: 'Rent', value: 5)];

  test('every chart type has a bundled renderer', () async {
    for (final type in ShadcnChartType.values) {
      final html = await rootBundle.loadString(type.packageAssetKey);
      // ShadcnChartView inserts the first payload after this tag.
      expect(html, contains('<head>'), reason: type.name);
    }
  });

  test('an update resets options set by the previous one', () {
    Set<String> keys(ShadcnChartData data) => data.toJson().keys.toSet();

    expect(
      keys(const CategoryBarChartData(data: data, series: series)),
      keys(
        const CategoryBarChartData(
          data: data,
          series: series,
          colors: [Colors.red],
          tickLength: 3,
          activeIndex: 0,
          negativeColor: Colors.red,
        ),
      ),
    );
    expect(
      keys(const PieChartData(segments: segments)),
      keys(
        const PieChartData(
          segments: segments,
          innerSegments: segments,
          activeKey: 'rent',
          centerLabel: 'Total',
        ),
      ),
    );
    expect(
      keys(const RadialChartData(segments: segments)),
      keys(const RadialChartData(segments: segments, maxValue: 100)),
    );
  });

  test('area markers are cleared by an update without them', () {
    const marker = ChartMarker(
      category: 'January',
      value: 10,
      color: Color(0xff2563eb),
    );
    const marked = CategoryAreaChartData(
      data: data,
      series: series,
      maxValue: 20,
      markers: [marker],
    );
    const plain = CategoryAreaChartData(data: data, series: series);

    expect(marked.toJson()['markers'], [
      {
        'category': 'January',
        'value': 10,
        'color': '#2563eb',
        'borderColor': null,
      },
    ]);
    expect(plain.toJson()['markers'], isEmpty);
    expect(plain.toJson().keys, marked.toJson().keys);
  });

  test('point colors and series icons reach the renderer', () {
    const chart = CategoryLineChartData(
      series: [
        ChartSeries(key: 'spent', label: 'Spent', icon: ChartIcon.trendingUp),
      ],
      data: [
        CategorySeriesPoint(
          category: 'January',
          values: {'spent': 10},
          color: Color(0xff2563eb),
        ),
      ],
    );

    expect(chart.toJson()['series'], [
      {'key': 'spent', 'label': 'Spent', 'icon': 'trendingUp'},
    ]);
    expect(chart.toJson()['data'], [
      {'category': 'January', 'spent': 10, 'fill': '#2563eb'},
    ]);
  });
}
