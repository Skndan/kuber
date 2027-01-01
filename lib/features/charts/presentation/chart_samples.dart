import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shadcn_chart/shadcn_chart.dart';

/// One chart variant of the showcase.
class ChartSample {
  const ChartSample(this.name, this.build);

  final String name;
  final ShadcnChartData Function(SampleNumbers numbers) build;
}

/// A tab of the showcase.
class ChartFamily {
  const ChartFamily(this.name, this.samples);

  final String name;
  final List<ChartSample> samples;
}

/// Made-up amounts. The same seed always gives the same amounts.
class SampleNumbers {
  SampleNumbers(int seed) : _random = Random(seed);

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
  ];
  static const _categories = ['Rent', 'Food', 'Travel', 'Bills', 'Fun'];
  static final _lastDay = DateTime(2026, 12, 31);

  final Random _random;

  int _amount(int min, int max) =>
      min + _random.nextInt((max - min) ~/ 10) * 10;

  Map<String, num> _inOut() => {
    'income': _amount(30000, 60000),
    'spent': _amount(12000, 45000),
  };

  late final months = [
    for (final month in _months)
      CategorySeriesPoint(category: month, values: _inOut()),
  ];

  /// Monthly change in savings, always with some months below zero.
  late final savings = [
    for (final (index, month) in _months.indexed)
      CategorySeriesPoint(
        category: month,
        values: {'saved': _amount(4000, 20000) * (index % 3 == 1 ? -1 : 1)},
      ),
  ];

  late final _spending = {
    for (final name in _categories) name: _amount(3000, 16000),
  };

  List<CategorySeriesPoint> spending({List<Color>? colors}) => [
    for (final (index, entry) in _spending.entries.indexed)
      CategorySeriesPoint(
        category: entry.key,
        values: {'spent': entry.value},
        color: colors?[index],
      ),
  ];

  late final segments = [
    for (final entry in _spending.entries)
      PieChartSegment(
        key: entry.key.toLowerCase(),
        label: entry.key,
        value: entry.value,
      ),
  ];

  late final lastMonthSegments = [
    for (final segment in segments)
      PieChartSegment(
        key: segment.key,
        label: segment.label,
        value: _amount(3000, 16000),
      ),
  ];

  late final budgetUsed = _amount(200, 950) ~/ 10;

  late final days = [
    for (var back = 89; back >= 0; back--)
      TimeSeriesPoint(
        date: DateTime(_lastDay.year, _lastDay.month, _lastDay.day - back),
        values: {'income': _amount(800, 3000), 'spent': _amount(300, 2400)},
      ),
  ];
}

const _palette = [
  Color(0xff2a9d8f),
  Color(0xffe76f51),
  Color(0xff457b9d),
  Color(0xffe9c46a),
  Color(0xfff4a261),
];

const _income = ChartSeries(
  key: 'income',
  label: 'Income',
  color: Color(0xff2a9d8f),
);
const _spent = ChartSeries(
  key: 'spent',
  label: 'Spent',
  color: Color(0xffe76f51),
);
const _inOut = [_income, _spent];
const _inOutIcons = [
  ChartSeries(
    key: 'income',
    label: 'Income',
    color: Color(0xff2a9d8f),
    icon: ChartIcon.trendingUp,
  ),
  ChartSeries(
    key: 'spent',
    label: 'Spent',
    color: Color(0xffe76f51),
    icon: ChartIcon.trendingDown,
  ),
];

const _rupees = ChartTooltipOptions(valuePrefix: '₹');
const _halfYear = 'January - June';

final chartFamilies = [
  ChartFamily('Area', [
    ChartSample('Default', (n) => _area(n)),
    ChartSample('Linear', (n) => _area(n, curve: ChartCurve.linear)),
    ChartSample('Step', (n) => _area(n, curve: ChartCurve.step)),
    ChartSample(
      'Stacked',
      (n) => _area(n, series: _inOut, stack: AreaStack.stacked),
    ),
    ChartSample(
      'Expanded',
      (n) => _area(n, series: _inOut, stack: AreaStack.expanded),
    ),
    ChartSample('Gradient', (n) => _area(n, series: _inOut, gradient: true)),
    ChartSample('Legend', (n) => _area(n, series: _inOut, legend: true)),
    ChartSample('Icons', (n) => _area(n, series: _inOutIcons, legend: true)),
    ChartSample('Axes', (n) => _area(n, series: _inOut, axis: true)),
    ChartSample(
      'Interactive',
      (n) => AreaChartData(
        title: 'Cash flow',
        description: 'Income and spending by day',
        valueLabel: 'Amount',
        series: _inOut,
        data: n.days,
        referenceDate: n.days.last.date,
      ),
    ),
  ]),
  ChartFamily('Bar', [
    ChartSample('Default', (n) => _bar(n)),
    ChartSample('Horizontal', (n) => _bar(n, horizontal: true)),
    ChartSample('Multiple', (n) => _bar(n, series: _inOut)),
    ChartSample(
      'Stacked',
      (n) => _bar(n, series: _inOut, stacked: true, legend: true),
    ),
    ChartSample('Label', (n) => _bar(n, labels: BarLabels.outside)),
    ChartSample(
      'Custom label',
      (n) => _bar(n, horizontal: true, labels: BarLabels.inside),
    ),
    ChartSample(
      'Mixed',
      (n) => CategoryBarChartData(
        title: 'Spending by category',
        description: 'June',
        series: const [_spent],
        data: n.spending(colors: _palette),
        horizontal: true,
        showGrid: false,
        tooltip: _rupees,
      ),
    ),
    ChartSample('Active', (n) => _bar(n, activeIndex: 2)),
    ChartSample(
      'Negative',
      (n) => CategoryBarChartData(
        title: 'Saved each month',
        description: _halfYear,
        series: const [
          ChartSeries(key: 'saved', label: 'Saved', color: Color(0xff2a9d8f)),
        ],
        data: n.savings,
        tickLength: 3,
        negativeColor: const Color(0xffe76f51),
        tooltip: _rupees,
      ),
    ),
    ChartSample(
      'Interactive',
      (n) => InteractiveBarChartData(
        title: 'Cash flow',
        description: 'Last 3 months',
        valueLabel: 'Amount',
        series: _inOut,
        activeSeriesKey: 'income',
        data: n.days,
      ),
    ),
  ]),
  ChartFamily('Line', [
    ChartSample('Default', (n) => _line(n)),
    ChartSample('Linear', (n) => _line(n, curve: ChartCurve.linear)),
    ChartSample('Step', (n) => _line(n, curve: ChartCurve.step)),
    ChartSample('Multiple', (n) => _line(n, series: _inOut, legend: true)),
    ChartSample('Dots', (n) => _line(n, dots: LineDots.filled)),
    ChartSample('Custom dots', (n) => _line(n, dots: LineDots.commit)),
    ChartSample(
      'Dot colors',
      (n) => CategoryLineChartData(
        title: 'Spending by category',
        description: 'June',
        series: const [_spent],
        data: n.spending(colors: _palette),
        dots: LineDots.filled,
        tooltip: _rupees,
      ),
    ),
    ChartSample(
      'Label',
      (n) => _line(n, dots: LineDots.filled, labels: LineLabels.value),
    ),
    ChartSample(
      'Custom label',
      (n) => _line(n, dots: LineDots.filled, labels: LineLabels.category),
    ),
    ChartSample(
      'Interactive',
      (n) => InteractiveLineChartData(
        title: 'Cash flow',
        description: 'Last 3 months',
        valueLabel: 'Amount',
        series: _inOut,
        activeSeriesKey: 'spent',
        data: n.days,
      ),
    ),
  ]),
  ChartFamily('Pie', [
    ChartSample('Default', (n) => _pie(n)),
    ChartSample('No separator', (n) => _pie(n, separators: false)),
    ChartSample('Label', (n) => _pie(n, labels: PieLabels.outside)),
    ChartSample(
      'Custom label',
      (n) => _pie(n, labels: PieLabels.outside, labelLines: false),
    ),
    ChartSample('Label list', (n) => _pie(n, labels: PieLabels.inside)),
    ChartSample('Legend', (n) => _pie(n, legend: true)),
    ChartSample('Donut', (n) => _pie(n, donut: true)),
    ChartSample('Donut active', (n) => _pie(n, donut: true, activeKey: 'food')),
    ChartSample('Donut text', (n) => _pie(n, donut: true, center: 'Spent')),
    ChartSample('Stacked', (n) => _pie(n, inner: n.lastMonthSegments)),
    ChartSample(
      'Interactive',
      (n) => _pie(
        n,
        description: 'Tap a slice',
        donut: true,
        activeKey: 'rent',
        selectable: true,
      ),
    ),
  ]),
  ChartFamily('Radar', [
    ChartSample('Default', (n) => _radar(n)),
    ChartSample('Dots', (n) => _radar(n, dots: true)),
    ChartSample('Multiple', (n) => _radar(n, series: _inOut)),
    ChartSample('Lines only', (n) => _radar(n, series: _inOut, filled: false)),
    ChartSample(
      'Custom label',
      (n) => _radar(n, series: _inOut, showValues: true),
    ),
    ChartSample('Radius axis', (n) => _radar(n, radiusAxis: true)),
    ChartSample('No grid', (n) => _radar(n, grid: RadarGrid.none, dots: true)),
    ChartSample('Filled grid', (n) => _radar(n, gridFill: true)),
    ChartSample('Circle grid', (n) => _radar(n, grid: RadarGrid.circle)),
    ChartSample(
      'Circle, no lines',
      (n) => _radar(n, grid: RadarGrid.circle, radialLines: false, dots: true),
    ),
    ChartSample(
      'Filled circle',
      (n) => _radar(n, grid: RadarGrid.circle, gridFill: true),
    ),
    ChartSample('Legend', (n) => _radar(n, series: _inOut, legend: true)),
    ChartSample('Icons', (n) => _radar(n, series: _inOutIcons, legend: true)),
  ]),
  ChartFamily('Radial', [
    ChartSample('Default', (n) => _radial(n)),
    ChartSample('Label', (n) => _radial(n, labels: true)),
    ChartSample('Grid', (n) => _radial(n, grid: true, track: false)),
    ChartSample('Legend', (n) => _radial(n, legend: true)),
    ChartSample('Text', (n) => _gauge(n)),
    ChartSample('Shape', (n) => _gauge(n, startAngle: 180, endAngle: 0)),
    ChartSample(
      'Stacked',
      (n) => RadialStackedChartData(
        title: 'June',
        description: 'Income and spending',
        centerLabel: 'Total',
        series: _inOut,
        values: n.months.last.values,
      ),
    ),
  ]),
  ChartFamily('Tooltip', [
    ChartSample(
      'Default',
      (n) => _tooltip(n, const ChartTooltipOptions(defaultIndex: 1)),
    ),
    ChartSample(
      'Line indicator',
      (n) => _tooltip(
        n,
        const ChartTooltipOptions(
          indicator: TooltipIndicator.line,
          defaultIndex: 1,
        ),
      ),
    ),
    ChartSample(
      'Dashed indicator',
      (n) => _tooltip(
        n,
        const ChartTooltipOptions(
          indicator: TooltipIndicator.dashed,
          defaultIndex: 1,
        ),
      ),
    ),
    ChartSample(
      'No indicator',
      (n) => _tooltip(
        n,
        const ChartTooltipOptions(
          indicator: TooltipIndicator.none,
          defaultIndex: 1,
        ),
      ),
    ),
    ChartSample(
      'No label',
      (n) => _tooltip(
        n,
        const ChartTooltipOptions(hideLabel: true, defaultIndex: 1),
      ),
    ),
    ChartSample(
      'Currency',
      (n) => _tooltip(
        n,
        const ChartTooltipOptions(valuePrefix: '₹', defaultIndex: 1),
      ),
    ),
    ChartSample(
      'Icons',
      (n) => _tooltip(
        n,
        const ChartTooltipOptions(defaultIndex: 1),
        series: _inOutIcons,
      ),
    ),
    ChartSample(
      'Total',
      (n) => _tooltip(
        n,
        const ChartTooltipOptions(
          valuePrefix: '₹',
          showTotal: true,
          defaultIndex: 1,
        ),
      ),
    ),
  ]),
];

CategoryAreaChartData _area(
  SampleNumbers n, {
  List<ChartSeries> series = const [_income],
  ChartCurve curve = ChartCurve.natural,
  AreaStack stack = AreaStack.none,
  bool gradient = false,
  bool legend = false,
  bool axis = false,
}) => CategoryAreaChartData(
  title: series.length > 1 ? 'Income and spending' : 'Income',
  description: _halfYear,
  series: series,
  data: n.months,
  tickLength: 3,
  curve: curve,
  stack: stack,
  gradient: gradient,
  showLegend: legend,
  showYAxis: axis,
  tooltip: _rupees,
);

CategoryBarChartData _bar(
  SampleNumbers n, {
  List<ChartSeries> series = const [_spent],
  bool horizontal = false,
  bool stacked = false,
  bool legend = false,
  BarLabels labels = BarLabels.none,
  int? activeIndex,
}) => CategoryBarChartData(
  title: series.length > 1 ? 'Income and spending' : 'Spending',
  description: _halfYear,
  series: series,
  data: n.months,
  tickLength: labels == BarLabels.inside ? null : 3,
  horizontal: horizontal,
  stacked: stacked,
  showGrid: !horizontal,
  showLegend: legend,
  labels: labels,
  activeIndex: activeIndex,
  tooltip: _rupees,
);

CategoryLineChartData _line(
  SampleNumbers n, {
  List<ChartSeries> series = const [_spent],
  ChartCurve curve = ChartCurve.natural,
  LineDots dots = LineDots.none,
  LineLabels labels = LineLabels.none,
  bool legend = false,
}) => CategoryLineChartData(
  title: series.length > 1 ? 'Income and spending' : 'Spending',
  description: _halfYear,
  series: series,
  data: n.months,
  tickLength: 3,
  curve: curve,
  dots: dots,
  labels: labels,
  showLegend: legend,
  tooltip: _rupees,
);

PieChartData _pie(
  SampleNumbers n, {
  String description = 'June',
  bool donut = false,
  bool separators = true,
  bool legend = false,
  bool labelLines = true,
  bool selectable = false,
  PieLabels labels = PieLabels.none,
  List<PieChartSegment>? inner,
  String? activeKey,
  String? center,
}) => PieChartData(
  title: 'Spending by category',
  description: inner == null ? description : 'May inside, June outside',
  segments: n.segments,
  innerSegments: inner,
  colors: _palette,
  donut: donut,
  separators: separators,
  labels: labels,
  labelLines: labelLines,
  showLegend: legend,
  activeKey: activeKey,
  selectable: selectable,
  centerLabel: center,
  tooltip: _rupees,
);

RadarChartData _radar(
  SampleNumbers n, {
  List<ChartSeries> series = const [_spent],
  RadarGrid grid = RadarGrid.polygon,
  bool radialLines = true,
  bool gridFill = false,
  bool filled = true,
  bool dots = false,
  bool radiusAxis = false,
  bool showValues = false,
  bool legend = false,
}) => RadarChartData(
  title: series.length > 1 ? 'Income and spending' : 'Spending',
  description: _halfYear,
  series: series,
  data: n.months,
  tickLength: showValues ? 3 : null,
  grid: grid,
  radialLines: radialLines,
  gridFill: gridFill,
  filled: filled,
  dots: dots,
  showRadiusAxis: radiusAxis,
  showValues: showValues,
  showLegend: legend,
  tooltip: _rupees,
);

RadialChartData _radial(
  SampleNumbers n, {
  bool labels = false,
  bool grid = false,
  bool track = true,
  bool legend = false,
}) => RadialChartData(
  title: 'Spending by category',
  description: 'June',
  segments: n.segments,
  colors: _palette,
  showLabels: labels,
  showGrid: grid,
  showTrack: track,
  showLegend: legend,
  tooltip: _rupees,
);

RadialChartData _gauge(
  SampleNumbers n, {
  num startAngle = 90,
  num endAngle = -270,
}) => RadialChartData(
  title: 'Budget used',
  description: 'June',
  segments: [PieChartSegment(key: 'used', label: 'Used', value: n.budgetUsed)],
  colors: _palette,
  maxValue: 100,
  startAngle: startAngle,
  endAngle: endAngle,
  centerLabel: '% of budget',
  tooltip: const ChartTooltipOptions(valueSuffix: '%'),
);

CategoryBarChartData _tooltip(
  SampleNumbers n,
  ChartTooltipOptions tooltip, {
  List<ChartSeries> series = _inOut,
}) => CategoryBarChartData(
  title: 'Income and spending',
  description: 'Tap a bar to move the tooltip',
  series: series,
  data: n.months,
  tickLength: 3,
  stacked: true,
  tooltip: tooltip,
);
