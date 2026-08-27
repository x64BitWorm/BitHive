String diffFromNow(DateTime? input) {
  if (input == null) {
    return "";
  }

  final now = DateTime.now();
  final difference = now.difference(input);

  if (difference.inSeconds < 60) {
    return "now";
  } else if (difference.inMinutes < 60) {
    final minutes = difference.inMinutes;
    return "$minutes min ago";
  } else if (difference.inHours < 24) {
    final hours = difference.inHours;
    return "$hours ${hours == 1 ? 'hour' : 'hours'} ago";
  } else {
    final days = difference.inDays;
    return "$days ${days == 1 ? 'day' : 'days'} ago";
  }
}
