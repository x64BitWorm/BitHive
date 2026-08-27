const int dayInNanos = 86400000000000;   // 24h * 60m * 60s * 1e9 ns
const int _weekInNanos = 604800000000000;  // 7 * _dayInNanos

String intDurationToHumanReadable(int ticks) {
  if (ticks % _weekInNanos == 0) {
    final weeks = ticks ~/ _weekInNanos;
    return weeks == 1 ? '1 Week' : '$weeks Weeks';
  }

  if (ticks % dayInNanos == 0) {
    final days = ticks ~/ dayInNanos;
    return days == 1 ? '1 Day' : '$days Days';
  }

  final days = ticks / dayInNanos;
  return '${days.toStringAsFixed(1)} Days';
}
