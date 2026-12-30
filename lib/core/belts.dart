import 'dart:ui';

/// The belts, and how many days of a task earn each one.
enum Belt {
  white('White', 1, Color(0xFFF6EFE2)),
  yellow('Yellow', 7, Color(0xFFF7CD52)),
  orange('Orange', 30, Color(0xFFF0934A)),
  teal('Teal', 100, Color(0xFF62B0B8)),
  brown('Brown', 365, Color(0xFF8A5835)),
  black('Black', 1000, Color(0xFF0A0C0D));

  const Belt(this.label, this.day, this.color);

  final String label;
  final int day;
  final Color color;

  Belt? get next => index + 1 < Belt.values.length ? Belt.values[index + 1] : null;

  /// True where dark text can't be read on this colour.
  bool get isDark => this == brown || this == black;

  /// The belt for this many finished days. Everyone starts with white.
  static Belt forDays(int days) =>
      Belt.values.lastWhere((b) => days >= b.day, orElse: () => Belt.white);

  /// "18 days to orange"
  static String toNext(int days) {
    final next = forDays(days).next;
    if (next == null) return 'Your last belt';
    final left = next.day - days;
    return '$left ${left == 1 ? 'day' : 'days'} to ${next.label.toLowerCase()}';
  }

  /// How far along the way to the next belt, from 0 to 1.
  static double progress(int days) {
    final now = forDays(days);
    final next = now.next;
    if (next == null) return 1;
    final start = now == Belt.white ? 0 : now.day;
    return ((days - start) / (next.day - start)).clamp(0.0, 1.0);
  }
}
