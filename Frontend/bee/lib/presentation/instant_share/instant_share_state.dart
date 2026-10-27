import '../../models/progress_block.dart';

abstract class InstantShareState {}

class InstantShareInitialState extends InstantShareState {}

class InstantShareBaseState extends InstantShareState {
  final ProgressBlock? progressBlock;

  InstantShareBaseState({this.progressBlock});

  InstantShareBaseState copyWith({
    List<String>? files,
    ProgressBlock? progressBlock,
  }) {
    return InstantShareBaseState(
      progressBlock: progressBlock ?? this.progressBlock,
    );
  }

  InstantShareBaseState zeroWith({
    bool? progressBlock,
  }) {
    return InstantShareBaseState(
      progressBlock: progressBlock == true ? null : this.progressBlock,
    );
  }
}
