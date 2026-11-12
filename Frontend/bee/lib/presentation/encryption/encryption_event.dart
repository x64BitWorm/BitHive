abstract class EncryptionEvent {}

class EncryptionOpenedEvent extends EncryptionEvent {}

class EncryptionAddKeyEvent extends EncryptionEvent {
  final String? id;
  final String? value;

  EncryptionAddKeyEvent({
    this.id,
    this.value
  });
}

class EncryptionSelectKeyEvent extends EncryptionEvent {
  final String id;

  EncryptionSelectKeyEvent({
    required this.id,
  });
}

class EncryptionDisableKeyEvent extends EncryptionEvent {
  EncryptionDisableKeyEvent();
}

class EncryptionDeleteKeyEvent extends EncryptionEvent {
  final String id;

  EncryptionDeleteKeyEvent({
    required this.id,
  });
}
