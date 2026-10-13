import '../../models/progress_block.dart';

abstract class InstantShareState {}

class InstantShareInitialState extends InstantShareState {}

class InstantShareBaseState extends InstantShareState {
  final List<String> files;
  final ProgressBlock? progressBlock;

  InstantShareBaseState({required this.files, this.progressBlock});

  InstantShareBaseState copyWith({
    List<String>? files,
    ProgressBlock? progressBlock,
  }) {
    return InstantShareBaseState(
      files: this.files,
      progressBlock: progressBlock ?? this.progressBlock,
    );
  }

  InstantShareBaseState zeroWith({
    bool? progressBlock,
  }) {
    return InstantShareBaseState(
      files: files,
      progressBlock: progressBlock == true ? null : this.progressBlock,
    );
  }
}
