import 'package:bit_hive/l10n/l10n.dart';

const int dayInNanos = 86400000000000;   // 24h * 60m * 60s * 1e9 ns
const int _weekInNanos = 604800000000000;  // 7 * _dayInNanos

String intDurationToHumanReadable(int ticks) {
  if (ticks % _weekInNanos == 0) {
    final weeks = ticks ~/ _weekInNanos;
    return l10n.durationWeeks(weeks);
  }

  if (ticks % dayInNanos == 0) {
    final days = ticks ~/ dayInNanos;
    return l10n.durationDays(days);
  }

  final days = ticks / dayInNanos;
  return l10n.durationDaysFractional(days.toStringAsFixed(1));
}

String formatDate(DateTime? date, {bool includeYear = false}) {
  if (date == null) return '-';
  final months = [
    l10n.monthJan, l10n.monthFeb, l10n.monthMar, l10n.monthApr, l10n.monthMay, l10n.monthJun,
    l10n.monthJul, l10n.monthAug, l10n.monthSep, l10n.monthOct, l10n.monthNov, l10n.monthDec,
  ];
  return '${date.day} ${months[date.month - 1]}${includeYear ? (" ${date.year}") : ""}, '
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}
