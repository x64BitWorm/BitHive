enum ProgressBlockStatus {
  syncing,
  done,
  fail,
}

class ProgressBlock {
  final String title;
  final int value;
  final int maxValue;
  final ProgressBlockStatus status;

  const ProgressBlock({
    required this.title,
    required this.value,
    required this.maxValue,
    this.status = ProgressBlockStatus.syncing,
  });
}
