import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../services/storage_service.dart';

// events
sealed class FolderInputEvent {}

class FolderInputChanged extends FolderInputEvent {
  final String value;
  FolderInputChanged(this.value);
}

class FolderInputInit extends FolderInputEvent {
  final String initialValue;
  FolderInputInit(this.initialValue);
}

class FolderInputSelectDir extends FolderInputEvent {}

// states
sealed class FolderInputState {}

class FolderInputReady extends FolderInputState {
  final String value;
  FolderInputReady(this.value);
}

// bloc
class FolderInputBloc extends Bloc<FolderInputEvent, FolderInputState> {
  final StorageService storageService = getIt<StorageService>();

  FolderInputBloc() : super(FolderInputReady('')) {
    on<FolderInputInit>((event, emit) {
      emit(FolderInputReady(event.initialValue));
    });

    on<FolderInputChanged>((event, emit) {
      emit(FolderInputReady(event.value));
    });

    on<FolderInputSelectDir>((event, emit) async {
      var folder = await storageService.selectFolder();
      if (folder == null) {
        return;
      }

      emit(FolderInputReady(folder));
    });
  }
}
