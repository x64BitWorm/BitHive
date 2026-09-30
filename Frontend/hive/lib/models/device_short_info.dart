class DeviceShortInfo {
  final String name;
  final int id;
  final String? lastConnect;
  final String firstConnect;
  final int permissions;

  const DeviceShortInfo({
    required this.name,
    required this.id,
    this.lastConnect,
    required this.firstConnect,
    required this.permissions,
  });
}
