abstract class CreateHiveState {}

class CreateHiveInitialState extends CreateHiveState {
  final String initialFolderPath;

  CreateHiveInitialState({this.initialFolderPath = ''});
}

class CreateHiveProceedState extends CreateHiveState {}
