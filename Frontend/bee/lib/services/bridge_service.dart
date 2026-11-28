import 'dart:async';
import 'dart:ffi';
import 'dart:isolate';
import 'package:bit_hive/services/settings_service.dart';
import 'package:external_path/external_path.dart';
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
typedef InJsonFnOutJsonNative = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<NativeFunction<NativeFn>>);

typedef InJsonOutErrorDart = Pointer<Utf8> Function(Pointer<Utf8>);
typedef InJsonOutJsonDart = Pointer<Utf8> Function(Pointer<Utf8>);
typedef InVoidOutJsonDart = Pointer<Utf8> Function();
typedef InBoolOutVoidDart = void Function(bool);
typedef InVoidOutVoidDart = void Function();
typedef InJsonFnOutJsonDart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<NativeFunction<NativeFn>>);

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
  final GoRegisterDart _connectStartListenerPointer;
  final InBoolOutVoidDart _connectPutInputPointer;
  final InVoidOutJsonDart _flowGetBackupProfilePointer;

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
    final GoRegisterDart connectStartListenerPointer = nativeLib
        .lookup<NativeFunction<GoRegisterNative>>('BeeConnectStartListener')
        .asFunction();
    final connectPutInputPointer = nativeLib
        .lookup<NativeFunction<InBoolOutVoidNative>>('BeeConnectPutInput')
        .asFunction<InBoolOutVoidDart>();
    final flowGetBackupProfilePointer = nativeLib
        .lookup<NativeFunction<InVoidOutJsonNative>>('BeeFlowGetBackupProfile')
        .asFunction<InVoidOutJsonDart>();

    return BridgeService._(
      nativeLib,
      startPointer,
      stopPointer,
      isStartedPointer,
      isHiveAddedPointer,
      connectStartListenerPointer,
      connectPutInputPointer,
      flowGetBackupProfilePointer,
    );
  }

  BridgeService._(
      this._nativeLib,
      this._startPointer,
      this._stopPointer,
      this._isStartedPointer,
      this._isHiveAddedPointer,
      this._connectStartListenerPointer,
      this._connectPutInputPointer,
      this._flowGetBackupProfilePointer,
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

    final downloadsDir = await ExternalPath.getExternalStoragePublicDirectory(
      ExternalPath.DIRECTORY_DOWNLOAD,
    );

    final settings = await _settingsService.getSettings();

    return _beeStart(BeeStartIn(
      workingPath: appDocumentsDir,
      downloadsPath: downloadsDir,
      encryptWithKey: settings.encryptWithKey,
      listenPort: 13817,
    ));
  }

  String? beeStop() {
    final resultPtr = _stopPointer();
    return takeOwnedString(_nativeLib, resultPtr);
  }

  GeneralStatusOut beeIsStarted() {
    final resultPtr = _isStartedPointer();
    final result = takeOwnedString(_nativeLib, resultPtr)!;
    return deserialize<GeneralStatusOut>(result, GeneralStatusOut.fromJson);
  }

  GeneralStatusOut beeIsHiveAdded() {
    final resultPtr = _isHiveAddedPointer();
    final result = takeOwnedString(_nativeLib, resultPtr)!;
    return deserialize<GeneralStatusOut>(result, GeneralStatusOut.fromJson);
  }

  Future<GeneralStatusOut> beeIsHostDetected(IsHostDetectedIn dto) async {
    final result = await Isolate.run(() {
      final dtoJson = serialize(dto, dto.toJson);
      final nativeLib = DynamicLibrary.open("bithive.so");
      final isHostDetectedPointer = nativeLib
          .lookup<NativeFunction<InJsonOutJsonNative>>('BeeIsHostDetected')
          .asFunction<InJsonOutJsonDart>();
      final resultPtr = isHostDetectedPointer(dtoJson.toNativeUtf8());
      return takeOwnedString(nativeLib, resultPtr)!;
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

  Future<String?> beeFlowSignup() async {
    final resultPtr = await Isolate.run(() {
      final nativeLib = DynamicLibrary.open("bithive.so");
      final flowSignupPointer = nativeLib
          .lookup<NativeFunction<InVoidOutJsonNative>>('BeeFlowSignup')
          .asFunction<InVoidOutJsonDart>();
      return flowSignupPointer();
    });
    return takeOwnedString(_nativeLib, resultPtr);
  }

  Future<GetBackupProfileOut> beeFlowGetBackupProfile() async {
    final resultPtr = _flowGetBackupProfilePointer();
    final resultStr = takeOwnedString(_nativeLib, resultPtr)!;
    final result = deserialize<GetBackupProfileOut>(resultStr, GetBackupProfileOut.fromJson);
    await _settingsService.updateLastBackupProfile(result);
    return result;
  }

  Future<String?> beeFlowSyncStart(SyncTreeIn dto) async {
    final dtoJson = serialize(dto, dto.toJson);
    final resultPtr = await Isolate.run(() {
      final nativeLib = DynamicLibrary.open("bithive.so");
      final flowSyncTreePointer = nativeLib
          .lookup<NativeFunction<InJsonOutErrorNative>>('BeeFlowSyncStart')
          .asFunction<InJsonOutErrorDart>();
      return flowSyncTreePointer(dtoJson.toNativeUtf8());
    });
    return takeOwnedString(_nativeLib, resultPtr);
  }

  Future<SyncProcessingStateOut> beeFlowSyncStatus() async {
    final result = await Isolate.run(() {
      final nativeLib = DynamicLibrary.open("bithive.so");
      final flowSyncStatusPointer = nativeLib
          .lookup<NativeFunction<InVoidOutJsonNative>>('BeeFlowSyncStatus')
          .asFunction<InVoidOutJsonDart>();
      final resultPtr = flowSyncStatusPointer();
      return takeOwnedString(nativeLib, resultPtr)!;
    });
    return deserialize<SyncProcessingStateOut>(result, SyncProcessingStateOut.fromJson);
  }

  Future<String?> beeFlowSyncWait() async {
    return await Isolate.run(() {
      final nativeLib = DynamicLibrary.open("bithive.so");
      final flowSyncWaitPointer = nativeLib
          .lookup<NativeFunction<InVoidOutJsonNative>>('BeeFlowSyncWait')
          .asFunction<InVoidOutJsonDart>();
      final resultPtr = flowSyncWaitPointer();
      return takeOwnedString(nativeLib, resultPtr);
    });
  }

  Future<String?> beeFlowSyncCancel() async {
    return await Isolate.run(() {
      final nativeLib = DynamicLibrary.open("bithive.so");
      final flowSyncCancelPointer = nativeLib
          .lookup<NativeFunction<InVoidOutJsonNative>>('BeeFlowSyncCancel')
          .asFunction<InVoidOutJsonDart>();
      final resultPtr = flowSyncCancelPointer();
      return takeOwnedString(nativeLib, resultPtr);
    });
  }

  Future<ListTreeOut> beeListTree(ListTreeIn dto) async {
    final result = await Isolate.run(() {
      final dtoJson = serialize(dto, dto.toJson);
      final nativeLib = DynamicLibrary.open("bithive.so");
      final beeListTreePointer = nativeLib
          .lookup<NativeFunction<InJsonOutJsonNative>>('BeeListTree')
          .asFunction<InJsonOutJsonDart>();
      final resultPtr = beeListTreePointer(dtoJson.toNativeUtf8());
      return takeOwnedString(nativeLib, resultPtr)!;
    });
    return deserialize<ListTreeOut>(result, ListTreeOut.fromJson);
  }

  Future<KeysCommandOut> beeKeysCommand(KeysCommandIn dto) async {
    final result = await Isolate.run(() {
      final dtoJson = serialize(dto, dto.toJson);
      final nativeLib = DynamicLibrary.open("bithive.so");
      final beePointer = nativeLib
          .lookup<NativeFunction<InJsonOutJsonNative>>('BeeKeysCommand')
          .asFunction<InJsonOutJsonDart>();
      final resultPtr = beePointer(dtoJson.toNativeUtf8());
      return takeOwnedString(nativeLib, resultPtr)!;
    });
    return deserialize<KeysCommandOut>(result, KeysCommandOut.fromJson);
  }

  Future<GetThumbnailsOut> beeGetThumbnails(GetThumbnailsIn dto) async {
    final result = await Isolate.run(() {
      final dtoJson = serialize(dto, dto.toJson);
      final nativeLib = DynamicLibrary.open("bithive.so");
      final beePointer = nativeLib
          .lookup<NativeFunction<InJsonOutJsonNative>>('BeeGetThumbnails')
          .asFunction<InJsonOutJsonDart>();
      final resultPtr = beePointer(dtoJson.toNativeUtf8());
      return takeOwnedString(nativeLib, resultPtr)!;
    });
    return deserialize<GetThumbnailsOut>(result, GetThumbnailsOut.fromJson);
  }

  String? _beeStart(BeeStartIn dto) {
    final dtoJson = serialize(dto, dto.toJson);
    final resultPtr = _startPointer(dtoJson.toNativeUtf8());
    return takeOwnedString(_nativeLib, resultPtr);
  }
}

String? takeOwnedString(DynamicLibrary nativeLib, Pointer<Utf8> ptr) {
  if (ptr == nullptr) {
    return null;
  }
  try {
    return ptr.toDartString();
  } finally {
    final free = nativeLib.lookupFunction<
        Void Function(Pointer<Utf8>),
        void Function(Pointer<Utf8>)>('FreeString');
    free(ptr);
  }
}
