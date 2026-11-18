abstract class ExploreFilesEvent {}

class ExploreFilesReloadEvent extends ExploreFilesEvent {
  final String path;
  final bool soft;

  ExploreFilesReloadEvent({required this.path, this.soft = false});
}

class ExploreFilesOpenFileEvent extends ExploreFilesEvent {
  final String path;
  final String beePath;

  ExploreFilesOpenFileEvent({required this.path, required this.beePath});
}

class ExploreFilesFilterChangedEvent extends ExploreFilesEvent {
  final String filter;

  ExploreFilesFilterChangedEvent({required this.filter});
}

class ExploreFilesVisibleChanged extends ExploreFilesEvent {
  final Set<String> visible;

  ExploreFilesVisibleChanged({required this.visible});
}

class ExploreFilesShowLoadedChanged extends ExploreFilesEvent {
  ExploreFilesShowLoadedChanged();
}
