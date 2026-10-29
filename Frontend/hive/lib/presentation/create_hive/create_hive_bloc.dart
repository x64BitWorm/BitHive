import 'dart:io';

import 'package:bit_hive/models/settings_model.dart';
import 'package:bit_hive/presentation/create_hive/create_hive_event.dart';
import 'package:bit_hive/presentation/create_hive/create_hive_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../services/settings_service.dart';

class CreateHiveBloc extends Bloc<CreateHiveEvent, CreateHiveState> {
  final SettingsService settingsService = getIt<SettingsService>();

  CreateHiveBloc() : super(CreateHiveInitialState()) {
    on<CreateHiveInitEvent>((context, emit) async {
      final path = await settingsService.getDefaultHiveFolder();
      emit(CreateHiveInitialState(initialFolderPath: path));
    });

    on<CreateHiveProceedEvent>((context, emit) async {
      final directory = Directory(context.path);
      await directory.create(recursive: true);
      settingsService.setSettings(SettingsModel(
        contentPath: context.path,
        backupContentPath: '',
      ));
      emit(CreateHiveProceedState());
    });

    add(CreateHiveInitEvent());
  }

}
