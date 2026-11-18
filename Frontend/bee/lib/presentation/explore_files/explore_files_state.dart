import '../../models/explore_files_models.dart';

abstract class ExploreFilesState {}

class ExploreFilesInitialState extends ExploreFilesState {}

class ExploreFilesBaseState extends ExploreFilesState {
  final String path;
  final String? beePath;
  final String? filter;
  final bool showLoaded;
  final List<ListTreeEntryDto> entries;

  ExploreFilesBaseState({required this.path, this.beePath, this.filter, required this.showLoaded, required this.entries});
}
