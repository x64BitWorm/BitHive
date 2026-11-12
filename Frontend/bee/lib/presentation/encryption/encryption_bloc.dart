import 'package:bit_hive/models/settings_model.dart';
import 'package:bit_hive/services/bridge_service.dart';
import 'package:bit_hive/services/settings_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../main.dart';
import '../../models/bridge_models.dart';
import 'encryption_event.dart';
import 'encryption_state.dart';

class EncryptionBloc extends Bloc<EncryptionEvent, EncryptionState> {
  final SettingsService settingsService = getIt<SettingsService>();
  final BridgeService bridgeService = getIt<BridgeService>();

  EncryptionBloc() : super(EncryptionState(keys: [])) {
    on<EncryptionOpenedEvent>((event, emit) async {
      final settings = await settingsService.getSettings();
      final result = await bridgeService.beeKeysCommand(KeysCommandIn(
        command: "list",
      ));
      emit(EncryptionState(
        activeKey: settings.encryptWithKey,
        keys: result.keys,
      ));
    });

    on<EncryptionAddKeyEvent>((event, emit) async {
      final result = await bridgeService.beeKeysCommand(KeysCommandIn(
        command: "add",
        key: KeyPair(
          id: event.id,
          value: event.value,
        ),
      ));
      if (result.error?.error != null) {
        return;
      }
      add(EncryptionOpenedEvent());
    });

    on<EncryptionSelectKeyEvent>((event, emit) async {
      await settingsService.setSettings(SettingsModel(
        encryptWithKey: event.id,
      ));
      add(EncryptionOpenedEvent());
    });

    on<EncryptionDisableKeyEvent>((event, emit) async {
      await settingsService.removeSettings(encryptWithKey: true);
      add(EncryptionOpenedEvent());
    });

    on<EncryptionDeleteKeyEvent>((event, emit) async {
      final result = await bridgeService.beeKeysCommand(KeysCommandIn(
        command: "remove",
        key: KeyPair(
          id: event.id,
        ),
      ));
      if (result.error?.error != null) {
        return;
      }
      add(EncryptionOpenedEvent());
    });
  }
}
