import 'dart:async';
import 'dart:ffi';
import 'dart:isolate';
import 'package:bit_hive/services/settings_service.dart';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../main.dart';
import '../models/bridge_models.dart';
import '../models/last_sync_model.dart';
import '../utils/json.dart';

typedef InJsonOutErrorNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef InJsonOutJsonNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef InVoidOutJsonNative = Pointer<Utf8> Function();
typedef InBoolOutVoidNative = Void Function(Bool);
typedef InVoidOutVoidNative = Void Function();

typedef InJsonOutErrorDart = Pointer<Utf8> Function(Pointer<Utf8>);
typedef InJsonOutJsonDart = Pointer<Utf8> Function(Pointer<Utf8>);
typedef InVoidOutJsonDart = Pointer<Utf8> Function();
typedef InBoolOutVoidDart = void Function(bool);
typedef InVoidOutVoidDart = void Function();

typedef NativeFn = Void Function(Pointer<Utf8>);
typedef GoRegisterNative = Void Function(Pointer<NativeFunction<NativeFn>>);
typedef GoRegisterDart = void Function(Pointer<NativeFunction<NativeFn>>);

// Interface to BitHive binary
class BridgeService {
  final SettingsService _settingsService = getIt<SettingsService>();
  final DynamicLibrary _nativeLib;

  final InJsonOutErrorDart _startPointer;
  final InVoidOutJsonDart _stopPointer;
  final InVoidOutJsonDart _isStartedPointer;
  final InVoidOutJsonDart _isHiveAddedPointer;
  final InVoidOutJsonDart _isHostDetectedPointer;
  final GoRegisterDart _connectStartListenerPointer;
  final InBoolOutVoidDart _connectPutInputPointer;
  final InVoidOutJsonDart _flowSignupPointer;
  final InVoidOutJsonDart _flowGetBackupProfilePointer;
  final InJsonOutJsonDart _flowSyncTreePointer;

  static Future<BridgeService> init() async {
    final nativeLib = DynamicLibrary.open("bithive.so");

    final startPointer = nativeLib
        .lookup<NativeFunction<InJsonOutErrorNative>>('BeeStart')
        .asFunction<InJsonOutErrorDart>();
    final stopPointer = nativeLib
        .lookup<NativeFunction<InVoidOutJsonNative>>('BeeStop')
        .asFunction<InVoidOutJsonDart>();
    final isStartedPointer = nativeLib
        .lookup<NativeFunction<InVoidOutJsonNative>>('BeeIsStarted')
        .asFunction<InVoidOutJsonDart>();
    final isHiveAddedPointer = nativeLib
        .lookup<NativeFunction<InVoidOutJsonNative>>('BeeIsHiveAdded')
        .asFunction<InVoidOutJsonDart>();
    final isHostDetectedPointer = nativeLib
        .lookup<NativeFunction<InVoidOutJsonNative>>('BeeIsHostDetected')
        .asFunction<InVoidOutJsonDart>();
    final GoRegisterDart connectStartListenerPointer = nativeLib
        .lookup<NativeFunction<GoRegisterNative>>('BeeConnectStartListener')
        .asFunction();
    final connectPutInputPointer = nativeLib
        .lookup<NativeFunction<InBoolOutVoidNative>>('BeeConnectPutInput')
        .asFunction<InBoolOutVoidDart>();
    final flowSignupPointer = nativeLib
        .lookup<NativeFunction<InVoidOutJsonNative>>('BeeFlowSignup')
        .asFunction<InVoidOutJsonDart>();
    final flowGetBackupProfilePointer = nativeLib
        .lookup<NativeFunction<InVoidOutJsonNative>>('BeeFlowGetBackupProfile')
        .asFunction<InVoidOutJsonDart>();
    final flowSyncTreePointer = nativeLib
        .lookup<NativeFunction<InJsonOutJsonNative>>('BeeFlowSyncTree')
        .asFunction<InJsonOutJsonDart>();

    return BridgeService._(
      nativeLib,
      startPointer,
      stopPointer,
      isStartedPointer,
      isHiveAddedPointer,
      isHostDetectedPointer,
      connectStartListenerPointer,
      connectPutInputPointer,
      flowSignupPointer,
      flowGetBackupProfilePointer,
      flowSyncTreePointer,
    );
  }

  BridgeService._(
      this._nativeLib,
      this._startPointer,
      this._stopPointer,
      this._isStartedPointer,
      this._isHiveAddedPointer,
      this._isHostDetectedPointer,
      this._connectStartListenerPointer,
      this._connectPutInputPointer,
      this._flowSignupPointer,
      this._flowGetBackupProfilePointer,
      this._flowSyncTreePointer,
      );

  Future<String?> beeEnsureStarted() async {
    final status = beeIsStarted();
    if (status.active) {
      return null;
    }

    final appDocumentsDir = (await getApplicationSupportDirectory()).path;
    if (appDocumentsDir.isEmpty) {
      return "Internal path is empty";
    }

    return _beeStart(BeeStartIn(
      workingPath: appDocumentsDir,
      listenPort: 13817,
    ));
  }

  String? beeStop() {
    final resultPtr = _stopPointer();
    return resultPtr == nullptr ? null : resultPtr.toDartString();
  }

  GeneralStatusOut beeIsStarted() {
    final resultPtr = _isStartedPointer();
    final result = resultPtr.toDartString();
    return deserialize<GeneralStatusOut>(result, GeneralStatusOut.fromJson);
  }

  GeneralStatusOut beeIsHiveAdded() {
    final resultPtr = _isHiveAddedPointer();
    final result = resultPtr.toDartString();
    return deserialize<GeneralStatusOut>(result, GeneralStatusOut.fromJson);
  }

  Future<GeneralStatusOut> beeIsHostDetected() async {
    final result = await Isolate.run(() {
      final nativeLib = DynamicLibrary.open("bithive.so");
      final isHostDetectedPointer = nativeLib
          .lookup<NativeFunction<InVoidOutJsonNative>>('BeeIsHostDetected')
          .asFunction<InVoidOutJsonDart>();
      final resultPtr = isHostDetectedPointer();
      return resultPtr.toDartString();
    });
    return deserialize<GeneralStatusOut>(result, GeneralStatusOut.fromJson);
  }

  void beeConnectStartListener(void Function(String) cb) {
    final callbackPointer = NativeCallable<NativeFn>.listener((Pointer<Utf8> value) {
      cb.call(value.toDartString());
    });
    _connectStartListenerPointer(callbackPointer.nativeFunction);
  }

  void beeConnectPutInput(bool approveResult) {
    _connectPutInputPointer(approveResult);
  }

  String? beeFlowSignup() {
    final resultPtr = _flowSignupPointer();
    return resultPtr == nullptr ? null : resultPtr.toDartString();
  }

  Future<GetBackupProfileOut> beeFlowGetBackupProfile() async {
    final resultPtr = _flowGetBackupProfilePointer();
    final resultStr = resultPtr.toDartString();
    final result = deserialize<GetBackupProfileOut>(resultStr, GetBackupProfileOut.fromJson);
    await _settingsService.updateLastBackupProfile(result);
    return result;
  }

  Future<SyncTreeOut> beeFlowSyncTree(SyncTreeIn dto) async {
    final dtoJson = serialize(dto, dto.toJson);
    final resultFtr = await Isolate.run(() {
      final nativeLib = DynamicLibrary.open("bithive.so");
      final flowSyncTreePointer = nativeLib
          .lookup<NativeFunction<InJsonOutJsonNative>>('BeeFlowSyncTree')
          .asFunction<InJsonOutJsonDart>();
      final resultPtr = flowSyncTreePointer(dtoJson.toNativeUtf8());
      return resultPtr.toDartString();
    });
    final result = deserialize<SyncTreeOut>(resultFtr, SyncTreeOut.fromJson);
    if (result.files != null) {
      var addedSize = 0;
      for (var file in result.files!) {
        addedSize += file.size;
      }
      await _settingsService.updateSyncStatus(result.files!.length, addedSize);
    }
    return result;
  }

  String? _beeStart(BeeStartIn dto) {
    final dtoJson = serialize(dto, dto.toJson);
    final resultPtr = _startPointer(dtoJson.toNativeUtf8());
    return resultPtr == nullptr ? null : resultPtr.toDartString();
  }
}
