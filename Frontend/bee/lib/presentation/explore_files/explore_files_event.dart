abstract class ExploreFilesEvent {}

class ExploreFilesReloadEvent extends ExploreFilesEvent {
  final String path;
  final bool soft;

  ExploreFilesReloadEvent({required this.path, this.soft = false});
}

class ExploreFilesOpenFileEvent extends ExploreFilesEvent {
  final String path;
  final String beePath;
  final bool? exists;

  ExploreFilesOpenFileEvent({required this.path, required this.beePath, this.exists});
}

class ExploreFilesFilterChangedEvent extends ExploreFilesEvent {
  final String filter;

  ExploreFilesFilterChangedEvent({required this.filter});
}
