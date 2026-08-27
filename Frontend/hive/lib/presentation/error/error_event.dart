abstract class ErrorEvent {}

class ShowErrorEvent extends ErrorEvent {
  final String title;
  final String message;
  final bool isFatal;

  ShowErrorEvent({
    required this.title,
    required this.message,
    this.isFatal = false,
  });
}

class DismissErrorEvent extends ErrorEvent {}
