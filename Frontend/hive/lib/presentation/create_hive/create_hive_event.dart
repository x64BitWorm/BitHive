abstract class CreateHiveEvent {}

class CreateHiveInitEvent extends CreateHiveEvent {}

class CreateHiveProceedEvent extends CreateHiveEvent {
  final String path;

  CreateHiveProceedEvent({this.path = ''});
}
