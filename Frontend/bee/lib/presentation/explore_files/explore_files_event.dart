abstract class ExploreFilesEvent {}

class ExploreFilesReloadEvent extends ExploreFilesEvent {
  final String path;

  ExploreFilesReloadEvent({required this.path});
}

class ExploreFilesOpenFileEvent extends ExploreFilesEvent {
  final String path;
  final String beePath;
  final bool? exists;

  ExploreFilesOpenFileEvent({required this.path, required this.beePath, this.exists});
}
