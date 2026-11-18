import 'dart:ffi';
import 'dart:isolate';
import 'package:bit_hive/services/settings_service.dart';
import 'package:bit_hive/services/storage_service.dart';
import 'package:ffi/ffi.dart';
import 'package:path_provider/path_provider.dart';

import '../main.dart';
import '../models/bridge_models.dart';
import '../utils/files.dart';
import '../utils/json.dart';
import 'networking_service.dart';

typedef InJsonOutErrorNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef InVoidOutJsonNative = Pointer<Utf8> Function();
typedef InBoolOutVoidNative = Void Function(Bool);
typedef InVoidOutVoidNative = Void Function();

typedef InJsonOutErrorDart = Pointer<Utf8> Function(Pointer<Utf8>);
typedef InVoidOutJsonDart = Pointer<Utf8> Function();
typedef InBoolOutVoidDart = void Function(bool);
typedef InVoidOutVoidDart = void Function();

typedef NativeFn = Void Function(Pointer<Utf8>);
typedef GoRegisterNative = Void Function(Pointer<NativeFunction<NativeFn>>);
typedef GoRegisterDart = void Function(Pointer<NativeFunction<NativeFn>>);

// Interface to BitHive binary
class BridgeService {
  final SettingsService _settingsService = getIt<SettingsService>();
  final NetworkingService _networkingService = getIt<NetworkingService>();
  final StorageService _storageService = getIt<StorageService>();

  final InVoidOutJsonDart _getHiveStatusPointer;
  final InJsonOutErrorDart _hiveStartPointer;
  final InVoidOutJsonDart _getHiveListDevices;
  final GoRegisterDart _signupCallback;
  final InBoolOutVoidDart _newDevicePutInputPointer;
  final InVoidOutVoidDart _newDeviceStopListener;
  final InJsonOutErrorDart _hiveUpdateDeviceSettings;
  final InVoidOutJsonDart _hiveStopPointer;
  final InJsonOutErrorDart _hiveSignoutDevicePointer;
  final InJsonOutErrorDart _hiveCleanCommandPointer;

  static Future<BridgeService> init() async {
    final nativeLib = DynamicLibrary.open("bithive.dll");
    final getHiveStatusPointer = nativeLib
        .lookup<NativeFunction<InVoidOutJsonNative>>('GetHiveStatus')
        .asFunction<InVoidOutJsonDart>();
    final hiveStartPointer = nativeLib
        .lookup<NativeFunction<InJsonOutErrorNative>>('HiveStart')
        .asFunction<InJsonOutErrorDart>();
    final getHiveListDevices = nativeLib
        .lookup<NativeFunction<InVoidOutJsonNative>>('HiveListDevices')
        .asFunction<InVoidOutJsonDart>();
    final GoRegisterDart signupCallback = nativeLib
        .lookup<NativeFunction<GoRegisterNative>>('NewDeviceStartListener')
        .asFunction();
    final newDevicePutInputPointer = nativeLib
        .lookup<NativeFunction<InBoolOutVoidNative>>('NewDevicePutInput')
        .asFunction<InBoolOutVoidDart>();
    final newDeviceStopListener = nativeLib
        .lookup<NativeFunction<InVoidOutVoidNative>>('NewDeviceStopListener')
        .asFunction<InVoidOutVoidDart>();
    final hiveUpdateDeviceSettings = nativeLib
        .lookup<NativeFunction<InJsonOutErrorNative>>('HiveUpdateDeviceSettings')
        .asFunction<InJsonOutErrorDart>();
    final hiveStopPointer = nativeLib
        .lookup<NativeFunction<InVoidOutJsonNative>>('HiveStop')
        .asFunction<InVoidOutJsonDart>();
    final hiveSignoutDevicePointer = nativeLib
        .lookup<NativeFunction<InJsonOutErrorNative>>('HiveSignoutDevice')
        .asFunction<InJsonOutErrorDart>();
    final hiveCleanCommandPointer = nativeLib
        .lookup<NativeFunction<InJsonOutErrorNative>>('HiveCleanCommand')
        .asFunction<InJsonOutErrorDart>();
    return BridgeService._(
      getHiveStatusPointer,
      hiveStartPointer,
      getHiveListDevices,
      signupCallback,
      newDevicePutInputPointer,
      newDeviceStopListener,
      hiveUpdateDeviceSettings,
      hiveStopPointer,
      hiveSignoutDevicePointer,
      hiveCleanCommandPointer,
    );
  }

  BridgeService._(
      this._getHiveStatusPointer,
      this._hiveStartPointer,
      this._getHiveListDevices,
      this._signupCallback,
      this._newDevicePutInputPointer,
      this._newDeviceStopListener,
      this._hiveUpdateDeviceSettings,
      this._hiveStopPointer,
      this._hiveSignoutDevicePointer,
      this._hiveCleanCommandPointer,
      );

  Future<String?> hiveEnsureStarted() async {
    final status = hiveGetStatus();
    if (status.active) {
      return null;
    }

    final settings = await _settingsService.getSettings();
    if (settings.contentPath == null) {
      return "Content path not set";
    }

    final appDocumentsDir = (await getApplicationSupportDirectory()).path;
    if (appDocumentsDir.isEmpty) {
      return "Internal path is empty";
    }

    final listeningInterface = await _networkingService.getWifiIpAddress();
    if (listeningInterface == null) {
      return "Cannot detect wifi interface";
    }

    final storageStatus = await _storageService.getStatus();
    if (storageStatus == null) {
      return "Cannot gather storage status";
    }
    final uploadBlocked = settings.maxSizeGb == null ? false : storageStatus.sizeGb >= settings.maxSizeGb!;

    return _hiveStart(HiveStartIn(
      workingPath: appDocumentsDir,
      contentPath: settings.contentPath!,
      backupContentPath: settings.backupContentPath!,
      instantPath: await getDesktopDownloads(),
      uploadBlocked: uploadBlocked,
      listenInterface: listeningInterface,
      listenPort: 13817,
    ));
  }

  bool hiveEnsureIsWritable() {
    final status = hiveGetStatus();
    return status.active && status.isWritable;
  }

  GetHiveStatusOut hiveGetStatus() {
    final resultPtr = _getHiveStatusPointer();
    final result = resultPtr.toDartString();
    return deserialize<GetHiveStatusOut>(result, GetHiveStatusOut.fromJson);
  }

  void newDeviceStartListener(void Function(String, String) cb) {
    final callbackPointer = NativeCallable<NativeFn>.listener((Pointer<Utf8> json) {
      final dto = deserialize<NewDeviceStartListenerOut>(json.toDartString(), NewDeviceStartListenerOut.fromJson);
      cb.call(dto.token, dto.beeIP);
    });
    _signupCallback(callbackPointer.nativeFunction);
  }

  void newDevicePutInput(bool approveResult) {
    _newDevicePutInputPointer(approveResult);
  }

  void newDeviceStopListener() {
    _newDeviceStopListener();
  }

  String? hiveStop() {
    final resultPtr = _hiveStopPointer();
    return resultPtr == nullptr ? null : resultPtr.toDartString();
  }

  HiveListDevicesOut hiveListDevices() {
    final resultPtr = _getHiveListDevices();
    final result = resultPtr.toDartString();
    return deserialize<HiveListDevicesOut>(result, HiveListDevicesOut.fromJson);
  }

  String? hiveUpdateDeviceSettings(HiveUpdateDeviceSettingsIn dto) {
    final dtoJson = serialize(dto, dto.toJson);
    final resultPtr = _hiveUpdateDeviceSettings(dtoJson.toNativeUtf8());
    return resultPtr == nullptr ? null : resultPtr.toDartString();
  }

  String? hiveSignoutDevice(HiveSignoutDeviceIn dto) {
    final dtoJson = serialize(dto, dto.toJson);
    final resultPtr = _hiveSignoutDevicePointer(dtoJson.toNativeUtf8());
    return resultPtr == nullptr ? null : resultPtr.toDartString();
  }

  Future<String?> hiveCleanCommand(HiveCleanCommandIn dto) async {
    final result = await Isolate.run(() {
      final dtoJson = serialize(dto, dto.toJson);
      final nativeLib = DynamicLibrary.open("bithive.dll");
      final hivePointer = nativeLib
          .lookup<NativeFunction<InJsonOutErrorNative>>('HiveCleanCommand')
          .asFunction<InJsonOutErrorDart>();
      final resultPtr = hivePointer(dtoJson.toNativeUtf8());
      return resultPtr == nullptr ? null : resultPtr.toDartString();
    });
    return result;
  }

  String? _hiveStart(HiveStartIn dto) {
    final dtoJson = serialize(dto, dto.toJson);
    final resultPtr = _hiveStartPointer(dtoJson.toNativeUtf8());
    return resultPtr == nullptr ? null : resultPtr.toDartString();
  }
}
