import '../../models/dashboard_item.dart';

abstract class HomeState {}

class HomeInitState extends HomeState {}

class HomeSetItemsState extends HomeState {
  final List<DashboardItem> items;
  final bool isHostDetected;

  HomeSetItemsState({required this.items, required this.isHostDetected});
}
