abstract class HomePresentationEvent {}

class HomeToastPresentationEvent extends HomePresentationEvent {
  final String message;

  HomeToastPresentationEvent({required this.message});
}

class SyncSettingsEvent extends HomePresentationEvent {}

class FilesSharedEvent extends HomePresentationEvent {
  final List<String>? files;

  FilesSharedEvent({required this.files});
}
