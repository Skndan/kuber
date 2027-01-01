part of 'shadcn_chart_models.dart';

/// Icons a [ChartSeries] can show in legends and tooltips.
enum ChartIcon {
  /// Rising trend line.
  trendingUp,

  /// Falling trend line.
  trendingDown,

  /// Upward arrow.
  arrowUp,

  /// Downward arrow.
  arrowDown,

  /// Footprints.
  footprints,

  /// Waves.
  waves,
}

/// How a line or area is drawn between points.
enum ChartCurve {
  /// Smooth curve that may overshoot the points.
  natural,

  /// Smooth curve that never overshoots the points.
  monotone,

  /// Straight segments.
  linear,

  /// Horizontal steps.
  step,
}

/// How several areas share the plot.
enum AreaStack {
  /// Areas overlap.
  none,

  /// Areas are added on top of each other.
  stacked,

  /// Areas are stacked and scaled to fill the full height.
  expanded,
}

/// Where bar values are printed.
enum BarLabels {
  /// No labels.
  none,

  /// The value sits at the end of each bar.
  outside,

  /// The category sits inside the bar and the value at its end.
  inside,
}

/// Marker drawn on each point of a line.
enum LineDots {
  /// No markers.
  none,

  /// Filled circles.
  filled,

  /// Ring markers on a short vertical stroke.
  commit,
}

/// Text printed above each point of a line.
enum LineLabels {
  /// No labels.
  none,

  /// The point value.
  value,

  /// The point category.
  category,
}

/// Where pie labels are printed.
enum PieLabels {
  /// No labels.
  none,

  /// Values around the pie.
  outside,

  /// Segment names on the slices.
  inside,
}

/// Background grid of a radar chart.
enum RadarGrid {
  /// Straight-edged rings.
  polygon,

  /// Circular rings.
  circle,

  /// No grid.
  none,
}

/// Color marker shown next to each tooltip row.
enum TooltipIndicator {
  /// Filled square.
  dot,

  /// Solid vertical line.
  line,

  /// Dashed vertical line.
  dashed,

  /// No marker.
  none,
}

/// Tooltip appearance.
class ChartTooltipOptions {
  /// Creates tooltip options.
  const ChartTooltipOptions({
    this.indicator = TooltipIndicator.dot,
    this.hideLabel = false,
    this.valuePrefix = '',
    this.valueSuffix = '',
    this.showTotal = false,
    this.locale,
    this.defaultIndex,
  });

  /// Marker shown next to each row.
  final TooltipIndicator indicator;

  /// Hides the category heading.
  final bool hideLabel;

  /// Text before each value, such as a currency symbol.
  final String valuePrefix;

  /// Text after each value, such as a unit.
  final String valueSuffix;

  /// Adds a row with the sum of all series.
  final bool showTotal;

  /// BCP 47 tag used to group digits, such as `en-IN`. Defaults to the device's.
  final String? locale;

  /// Point whose tooltip is open before the chart is touched.
  final int? defaultIndex;

  /// Serializes these options for the renderer.
  Map<String, Object?> toJson() => {
        'indicator': indicator.name,
        'hideLabel': hideLabel,
        'valuePrefix': valuePrefix,
        'valueSuffix': valueSuffix,
        'showTotal': showTotal,
        'locale': locale,
        'defaultIndex': defaultIndex,
      };
}

// The renderer keeps the previous value of any key missing from an update, so
// the classes below always send every option, including null ones.

/// Fields shared by the category area, bar, line, and radar charts.
abstract class CategoryChartData extends ShadcnChartData {
  /// Creates category chart data.
  const CategoryChartData({
    required this.data,
    required this.series,
    this.title,
    this.description,
    this.footerTitle,
    this.footerDescription,
    this.colors,
    this.tickLength,
    this.showGrid = true,
    this.showLegend = false,
    this.tooltip = const ChartTooltipOptions(),
    this.bare = false,
    this.animate = true,
  });

  /// Points in display order.
  final List<CategorySeriesPoint> data;

  /// Series metadata; each [ChartSeries.key] must appear in point values.
  final List<ChartSeries> series;

  /// Card title shown above the chart.
  final String? title;

  /// Optional subtitle shown below the title.
  final String? description;

  /// Optional footer heading below the chart.
  final String? footerTitle;

  /// Optional footer body text below the chart.
  final String? footerDescription;

  /// Optional fallback colors used by series without their own color.
  final List<Color>? colors;

  /// Shortens axis labels to this many characters.
  final int? tickLength;

  /// Shows the background grid.
  final bool showGrid;

  /// Shows a legend below the chart.
  final bool showLegend;

  /// Tooltip appearance.
  final ChartTooltipOptions tooltip;

  /// Draws only the chart on a transparent page, for use inside your own card.
  /// The title, description, and footer are hidden.
  final bool bare;

  /// Animates the first draw and later changes.
  final bool animate;

  /// Options specific to one chart family.
  Map<String, Object?> get _options;

  @override
  Map<String, Object?> toJson() => {
        if (title != null) 'title': title,
        if (description != null) 'description': description,
        if (footerTitle != null) 'footerTitle': footerTitle,
        if (footerDescription != null) 'footerDescription': footerDescription,
        'colors': colors == null ? null : _colorsToCssHex(colors!),
        'xKey': 'category',
        'tickLength': tickLength,
        'showGrid': showGrid,
        'showLegend': showLegend,
        'tooltip': tooltip.toJson(),
        'bare': bare,
        'animate': animate,
        'series': series.map((item) => item.toJson()).toList(),
        'data': data.map((item) => item.toJson()).toList(),
        ..._options,
      };
}

/// A dot on a [CategoryAreaChartData] plot.
class ChartMarker {
  /// Creates a marker.
  const ChartMarker({
    required this.category,
    required this.value,
    required this.color,
    this.borderColor,
  });

  /// [CategorySeriesPoint.category] the dot sits on.
  final String category;

  /// Height of the dot on the value axis.
  final num value;

  /// Fill color.
  final Color color;

  /// Ring color. Defaults to [color].
  final Color? borderColor;

  /// Serializes this marker for the renderer.
  Map<String, Object?> toJson() => {
        'category': category,
        'value': value,
        'color': _colorToCssHex(color),
        'borderColor':
            borderColor == null ? null : _colorToCssHex(borderColor!),
      };
}

/// Data for the category area chart.
class CategoryAreaChartData extends CategoryChartData {
  /// Creates category area chart data.
  const CategoryAreaChartData({
    required super.data,
    required super.series,
    super.title,
    super.description,
    super.footerTitle,
    super.footerDescription,
    super.colors,
    super.tickLength,
    super.showGrid,
    super.showLegend,
    super.tooltip,
    super.bare,
    super.animate,
    this.curve = ChartCurve.natural,
    this.stack = AreaStack.none,
    this.gradient = false,
    this.showYAxis = false,
    this.showXAxis = true,
    this.strokeWidth = 1,
    this.maxValue,
    this.markers = const [],
  });

  /// How the edge is drawn between points.
  final ChartCurve curve;

  /// How several series share the plot.
  final AreaStack stack;

  /// Fades each fill towards the axis.
  final bool gradient;

  /// Shows the value axis.
  final bool showYAxis;

  /// Shows category names below the plot.
  final bool showXAxis;

  /// Thickness of the edge.
  final double strokeWidth;

  /// Top of the value axis. Fits the data when null.
  final num? maxValue;

  /// Dots at fixed positions, shown once the area has finished moving.
  final List<ChartMarker> markers;

  @override
  ShadcnChartType get type => ShadcnChartType.areaCategory;

  @override
  Map<String, Object?> get _options => {
        'curve': curve.name,
        'stack': stack.name,
        'gradient': gradient,
        'showYAxis': showYAxis,
        'showXAxis': showXAxis,
        'strokeWidth': strokeWidth,
        'maxValue': maxValue,
        'markers': markers.map((item) => item.toJson()).toList(),
      };
}

/// Data for the category bar chart.
class CategoryBarChartData extends CategoryChartData {
  /// Creates category bar chart data.
  const CategoryBarChartData({
    required super.data,
    required super.series,
    super.title,
    super.description,
    super.footerTitle,
    super.footerDescription,
    super.colors,
    super.tickLength,
    super.showGrid,
    super.showLegend,
    super.tooltip,
    super.bare,
    super.animate,
    this.horizontal = false,
    this.stacked = false,
    this.labels = BarLabels.none,
    this.activeIndex,
    this.negativeColor,
  });

  /// Draws bars from left to right.
  final bool horizontal;

  /// Stacks the series instead of placing them side by side.
  final bool stacked;

  /// Where values are printed.
  final BarLabels labels;

  /// Point drawn with a dashed highlight.
  final int? activeIndex;

  /// Color for bars below zero.
  final Color? negativeColor;

  @override
  ShadcnChartType get type => ShadcnChartType.barCategory;

  @override
  Map<String, Object?> get _options => {
        'horizontal': horizontal,
        'stacked': stacked,
        'labels': labels.name,
        'activeIndex': activeIndex,
        'negativeColor':
            negativeColor == null ? null : _colorToCssHex(negativeColor!),
      };
}

/// Data for the category line chart.
class CategoryLineChartData extends CategoryChartData {
  /// Creates category line chart data.
  const CategoryLineChartData({
    required super.data,
    required super.series,
    super.title,
    super.description,
    super.footerTitle,
    super.footerDescription,
    super.colors,
    super.tickLength,
    super.showGrid,
    super.showLegend,
    super.tooltip,
    super.bare,
    super.animate,
    this.curve = ChartCurve.natural,
    this.dots = LineDots.none,
    this.labels = LineLabels.none,
    this.showYAxis = false,
  });

  /// How the line is drawn between points.
  final ChartCurve curve;

  /// Marker drawn on each point.
  final LineDots dots;

  /// Text printed above each point.
  final LineLabels labels;

  /// Shows the value axis.
  final bool showYAxis;

  @override
  ShadcnChartType get type => ShadcnChartType.lineCategory;

  @override
  Map<String, Object?> get _options => {
        'curve': curve.name,
        'dots': dots.name,
        'labels': labels.name,
        'showYAxis': showYAxis,
      };
}

/// Data for the radar chart.
class RadarChartData extends CategoryChartData {
  /// Creates radar chart data.
  const RadarChartData({
    required super.data,
    required super.series,
    super.title,
    super.description,
    super.footerTitle,
    super.footerDescription,
    super.colors,
    super.tickLength,
    super.showLegend,
    super.tooltip,
    super.bare,
    super.animate,
    this.grid = RadarGrid.polygon,
    this.radialLines = true,
    this.gridFill = false,
    this.filled = true,
    this.dots = false,
    this.showRadiusAxis = false,
    this.showValues = false,
  }) : super(showGrid: grid != RadarGrid.none);

  /// Shape of the background grid.
  final RadarGrid grid;

  /// Draws lines from the center to each category.
  final bool radialLines;

  /// Tints the grid with the first series color.
  final bool gridFill;

  /// Fills each shape; otherwise only outlines are drawn.
  final bool filled;

  /// Draws a marker on each point.
  final bool dots;

  /// Shows the value scale.
  final bool showRadiusAxis;

  /// Prints the values above each category name.
  final bool showValues;

  @override
  ShadcnChartType get type => ShadcnChartType.radar;

  @override
  Map<String, Object?> get _options => {
        'grid': grid.name,
        'radialLines': radialLines,
        'gridFill': gridFill,
        'filled': filled,
        'dots': dots,
        'showRadiusAxis': showRadiusAxis,
        'showValues': showValues,
      };
}

/// Fields shared by the configurable pie and radial charts.
abstract class SegmentChartData extends ShadcnChartData {
  /// Creates segment chart data.
  const SegmentChartData({
    required this.segments,
    this.title,
    this.description,
    this.footerTitle,
    this.footerDescription,
    this.colors,
    this.centerLabel,
    this.showLegend = false,
    this.tooltip = const ChartTooltipOptions(),
  });

  /// Segment definitions and values.
  final List<PieChartSegment> segments;

  /// Card title shown above the chart.
  final String? title;

  /// Optional subtitle shown below the title.
  final String? description;

  /// Optional footer heading below the chart.
  final String? footerTitle;

  /// Optional footer body text below the chart.
  final String? footerDescription;

  /// Optional fallback colors used by segments without their own color.
  final List<Color>? colors;

  /// Caption under the total in the center; null hides both.
  final String? centerLabel;

  /// Shows a legend below the chart.
  final bool showLegend;

  /// Tooltip appearance.
  final ChartTooltipOptions tooltip;

  /// Options specific to one chart family.
  Map<String, Object?> get _options;

  @override
  Map<String, Object?> toJson() => {
        ..._pieJson(
          title: title,
          description: description,
          footerTitle: footerTitle,
          footerDescription: footerDescription,
          segments: segments,
        ),
        'colors': colors == null ? null : _colorsToCssHex(colors!),
        'centerLabel': centerLabel,
        'showLegend': showLegend,
        'tooltip': tooltip.toJson(),
        ..._options,
      };
}

/// Data for the configurable pie and donut chart.
class PieChartData extends SegmentChartData {
  /// Creates pie chart data.
  const PieChartData({
    required super.segments,
    super.title,
    super.description,
    super.footerTitle,
    super.footerDescription,
    super.colors,
    super.centerLabel,
    super.showLegend,
    super.tooltip,
    this.innerSegments,
    this.donut = false,
    this.separators = true,
    this.labels = PieLabels.none,
    this.labelLines = true,
    this.activeKey,
    this.selectable = false,
  });

  /// Values for a second pie inside the first. Keys must match [segments].
  final List<PieChartSegment>? innerSegments;

  /// Cuts out the center.
  final bool donut;

  /// Leaves a gap between slices.
  final bool separators;

  /// Where labels are printed.
  final PieLabels labels;

  /// Connects outside labels to their slices.
  final bool labelLines;

  /// [PieChartSegment.key] of the enlarged slice.
  final String? activeKey;

  /// Lets a tap on a slice make it the active one.
  final bool selectable;

  @override
  ShadcnChartType get type => ShadcnChartType.pie;

  @override
  Map<String, Object?> get _options => {
        'innerData': innerSegments?.map((item) => item._datumJson).toList(),
        'donut': donut,
        'separators': separators,
        'labels': labels.name,
        'labelLines': labelLines,
        'activeKey': activeKey,
        'selectable': selectable,
      };
}

/// Data for the configurable radial bar chart.
///
/// With one segment, [maxValue], and [centerLabel] it works as a gauge.
class RadialChartData extends SegmentChartData {
  /// Creates radial chart data.
  const RadialChartData({
    required super.segments,
    super.title,
    super.description,
    super.footerTitle,
    super.footerDescription,
    super.colors,
    super.centerLabel,
    super.showLegend,
    super.tooltip,
    this.startAngle = 90,
    this.endAngle = -270,
    this.maxValue,
    this.showTrack = true,
    this.showGrid = false,
    this.showLabels = false,
  });

  /// Angle in degrees where bars begin; 90 is the top.
  final num startAngle;

  /// Angle in degrees where a full bar ends. Lower than [startAngle] runs
  /// clockwise.
  final num endAngle;

  /// Value of a full bar. Defaults to the largest segment.
  final num? maxValue;

  /// Shows the unfilled part of each bar.
  final bool showTrack;

  /// Shows a circular grid.
  final bool showGrid;

  /// Prints segment names on the bars.
  final bool showLabels;

  @override
  ShadcnChartType get type => ShadcnChartType.radial;

  @override
  Map<String, Object?> get _options => {
        'startAngle': startAngle,
        'endAngle': endAngle,
        'maxValue': maxValue,
        'showTrack': showTrack,
        'showGrid': showGrid,
        'showLabels': showLabels,
      };
}
