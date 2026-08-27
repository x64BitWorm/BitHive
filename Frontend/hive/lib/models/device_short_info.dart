class DeviceShortInfo {
  final String label;
  final int id;
  final String? lastConnect;
  final String firstConnect;

  const DeviceShortInfo({
    required this.label,
    required this.id,
    this.lastConnect,
    required this.firstConnect,
  });
}
