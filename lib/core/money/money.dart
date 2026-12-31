/// An amount in whole paise, so sums never pick up rounding errors.
extension type const Money(int paise) {
  const Money.rupees(int rupees) : this(rupees * 100);

  static const zero = Money(0);

  static final _pattern = RegExp(r'^(-?)(\d{0,12})(?:\.(\d{0,2}))?$');

  /// Accepts text such as "₹1,250.50". Throws [FormatException] otherwise.
  static Money parse(String text) =>
      tryParse(text) ?? (throw FormatException('Invalid amount', text));

  static Money? tryParse(String text) {
    final match = _pattern.firstMatch(text.replaceAll(RegExp(r'[₹,\s]'), ''));
    if (match == null) return null;
    final whole = match[2]!;
    final fraction = match[3] ?? '';
    if (whole.isEmpty && fraction.isEmpty) return null;
    final paise =
        (int.tryParse(whole) ?? 0) * 100 + int.parse(fraction.padRight(2, '0'));
    return Money(match[1] == '-' ? -paise : paise);
  }

  Money operator +(Money other) => Money(paise + other.paise);
  Money operator -(Money other) => Money(paise - other.paise);
  Money operator -() => Money(-paise);
  Money operator *(int factor) => Money(paise * factor);
  Money operator ~/(int divisor) => Money(paise ~/ divisor);
  bool operator <(Money other) => paise < other.paise;
  bool operator >(Money other) => paise > other.paise;

  /// For widgets that need a number. Never calculate with this.
  double get rupees => paise / 100;

  /// Plain text for an input field, such as "200" or "200.50".
  String get toInput {
    final text = paise.abs().toString().padLeft(3, '0');
    final split = text.length - 2;
    final fraction = text.substring(split);
    return '${paise < 0 ? '-' : ''}${text.substring(0, split)}'
        '${fraction == '00' ? '' : '.$fraction'}';
  }

  /// The share of [total]. With no total, any spending counts as all of it.
  double ratioOf(Money total) =>
      total.paise == 0 ? (paise > 0 ? 1 : 0) : paise / total.paise;
}
