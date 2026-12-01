import 'package:bit_hive/l10n/l10n.dart';

String diffFromNow(DateTime? input) {
  if (input == null) {
    return "";
  }

  final now = DateTime.now();
  final difference = now.difference(input);

  if (difference.inSeconds < 60) {
    return l10n.timeNow;
  } else if (difference.inMinutes < 60) {
    return l10n.minutesAgo(difference.inMinutes);
  } else if (difference.inHours < 24) {
    return l10n.hoursAgo(difference.inHours);
  } else {
    return l10n.daysAgo(difference.inDays);
  }
}
