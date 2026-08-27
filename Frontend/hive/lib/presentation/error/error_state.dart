abstract class ErrorState {}

class ErrorHiddenState extends ErrorState {}

class ErrorDisplayState extends ErrorState {
  final String title;
  final String message;
  final bool isFatal;

  ErrorDisplayState({
    required this.title,
    required this.message,
    required this.isFatal,
  });
}
