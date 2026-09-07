import '../../models/dashboard_item.dart';
import '../../models/progress_block.dart';

abstract class HomeState {}

class HomeInitState extends HomeState {}

class HomeSetItemsState extends HomeState {
  final List<DashboardItem> items;
  final bool isHostDetected;
  final ProgressBlock? progressBlock;

  HomeSetItemsState({
    required this.items,
    required this.isHostDetected,
    this.progressBlock,
  });

  HomeSetItemsState copyWith({
    ProgressBlock? progressBlock,
  }) {
    return HomeSetItemsState(
        items: this.items,
        isHostDetected: this.isHostDetected,
        progressBlock: progressBlock ?? this.progressBlock,
    );
  }

  HomeSetItemsState zeroWith({
    bool? progressBlock,
  }) {
    return HomeSetItemsState(
      items: this.items,
      isHostDetected: this.isHostDetected,
      progressBlock: progressBlock == true ? null : this.progressBlock,
    );
  }
}
