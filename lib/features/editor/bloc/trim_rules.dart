typedef TrimRange = ({Duration start, Duration end});

/// Keeps a selection inside the video, never longer than five seconds and
/// never so short that nothing can be seen.
class TrimRules {
  const TrimRules(this.length);

  final Duration length;

  static const _longest = Duration(seconds: 5);
  static const _shortest = Duration(seconds: 1);

  /// The camera can stop a moment late. That small extra part is kept, so a
  /// clip that isn't trimmed can be saved at once.
  static const _grace = Duration(milliseconds: 600);

  Duration get longest => length <= _longest + _grace ? length : _longest;

  Duration get shortest => length < _shortest ? length : _shortest;

  TrimRange get first => (start: Duration.zero, end: longest);

  TrimRange moveStart(TrimRange now, Duration to) {
    final earliest = _max(Duration.zero, now.end - longest);
    return (start: _clamp(to, earliest, now.end - shortest), end: now.end);
  }

  TrimRange moveEnd(TrimRange now, Duration to) {
    final latest = _min(length, now.start + longest);
    return (start: now.start, end: _clamp(to, now.start + shortest, latest));
  }

  TrimRange moveAll(TrimRange now, Duration start) {
    final size = now.end - now.start;
    final from = _clamp(start, Duration.zero, length - size);
    return (start: from, end: from + size);
  }

  static Duration _max(Duration a, Duration b) => a > b ? a : b;

  static Duration _min(Duration a, Duration b) => a < b ? a : b;

  static Duration _clamp(Duration v, Duration low, Duration high) =>
      v < low ? low : (v > high ? high : v);
}
