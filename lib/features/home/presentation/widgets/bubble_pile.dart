import 'dart:math';
import 'dart:ui';

typedef BubbleSpot = ({Offset center, double radius});

/// Smallest radius. Keeps every bubble easy to tap.
const minBubbleRadius = 28.0;

/// Drops one circle per value into a box of [width], each to the lowest free
/// spot. Area follows the value, so a bigger value is a bigger bubble.
///
/// Spots keep the order of [values] and never overlap.
({List<BubbleSpot> spots, double height}) pileBubbles(
  List<double> values,
  double width, {
  double gap = 4,
}) {
  final total = values.fold(0.0, (sum, value) => sum + value);
  if (total <= 0 || width <= 0) return (spots: const [], height: 0);

  // Aims to cover about 140 points of height across the full width.
  final scale = sqrt(width * 140 / pi);
  final largest = min(84.0, width * 0.26);
  final smallest = min(minBubbleRadius, largest);

  // Measured up from the floor. Each radius includes half of the gap.
  final placed = <({double x, double y, double r})>[];
  for (final value in values) {
    final r =
        (scale * sqrt(value / total)).clamp(smallest, largest).toDouble() +
        gap / 2;
    final spot = _lowestSpot(placed, r, width);
    placed.add((x: spot.dx, y: spot.dy, r: r));
  }

  final left = placed.map((c) => c.x - c.r).reduce(min);
  final right = placed.map((c) => c.x + c.r).reduce(max);
  final height = placed.map((c) => c.y + c.r).reduce(max);
  final shift = (width - right - left) / 2;
  return (
    spots: [
      for (final c in placed)
        (center: Offset(c.x + shift, height - c.y), radius: c.r - gap / 2),
    ],
    height: height,
  );
}

Offset _lowestSpot(
  List<({double x, double y, double r})> placed,
  double r,
  double width,
) {
  final walls = [r, width - r];
  final options = <Offset>[for (final x in walls) Offset(x, r)];

  for (final (i, a) in placed.indexed) {
    final reach = a.r + r;
    // On the floor, against a.
    final rise = r - a.y;
    if (rise.abs() <= reach) {
      final across = sqrt(reach * reach - rise * rise);
      options
        ..add(Offset(a.x - across, r))
        ..add(Offset(a.x + across, r));
    }
    // On a, against a wall.
    for (final x in walls) {
      final across = x - a.x;
      if (across.abs() <= reach) {
        options.add(Offset(x, a.y + sqrt(reach * reach - across * across)));
      }
    }
    // Resting between a and b.
    for (final b in placed.skip(i + 1)) {
      final dx = b.x - a.x;
      final dy = b.y - a.y;
      final apart = sqrt(dx * dx + dy * dy);
      final other = b.r + r;
      if (apart > reach + other) continue;
      final along =
          (reach * reach - other * other + apart * apart) / (2 * apart);
      final out = sqrt(max(0.0, reach * reach - along * along));
      final mid = Offset(a.x + dx * along / apart, a.y + dy * along / apart);
      final side = Offset(-dy * out / apart, dx * out / apart);
      options
        ..add(mid + side)
        ..add(mid - side);
    }
  }

  const slack = 0.001;
  bool fits(Offset spot) =>
      spot.dx >= r - slack &&
      spot.dx <= width - r + slack &&
      spot.dy >= r - slack &&
      placed.every(
        (c) => (Offset(c.x, c.y) - spot).distance >= c.r + r - slack,
      );

  // A spot on top of the pile against a wall always fits.
  return options.where(fits).reduce((a, b) => b.dy < a.dy - slack ? b : a);
}
