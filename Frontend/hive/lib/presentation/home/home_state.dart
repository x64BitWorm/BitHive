import '../../models/device_short_info.dart';

abstract class HomeState {}

class HomeInitialState extends HomeState {
  final List<DeviceShortInfo> devices;
  final int sizeGb;
  final int filesCount;

  HomeInitialState({
    required this.devices,
    required this.sizeGb,
    required this.filesCount,
  });
}

class HomeErrorState extends HomeState {
  final String errorMessage;

  HomeErrorState({required this.errorMessage});
}

class HomeAddDeviceState extends HomeState {}
