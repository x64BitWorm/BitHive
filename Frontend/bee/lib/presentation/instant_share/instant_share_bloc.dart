import 'package:bit_hive/services/worker_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../models/bridge_models.dart';
import '../../models/instant_share_call.dart';
import '../../models/progress_block.dart';
import '../../utils/files.dart';
import 'instant_share_event.dart';
import 'instant_share_state.dart';

class InstantShareBloc extends Bloc<InstantShareEvent, InstantShareState> {
  final InstantShareCall params;
  final WorkerService workerService = getIt<WorkerService>();

  InstantShareBloc({required this.params}): super(InstantShareInitialState()) {
    on<InstantShareInitEvent>((event, emit) async {
      void processProgressChange(SyncProcessingStateOut message) async {
        if (message.progress != null) {
          emit((state as InstantShareBaseState).copyWith(progressBlock: ProgressBlock(
            title: l10n.instantShareInProgress(message.progress!.files, message.progress!.filesTotal, bytesToHumanReadableSize(message.progress!.size)),
            value: message.progress!.files,
            maxValue: message.progress!.filesTotal,
          )));
        } else {
          emit((state as InstantShareBaseState).zeroWith(progressBlock: true));
        }
      }

      emit(InstantShareBaseState(
        progressBlock: ProgressBlock(title: l10n.instantShareStarting, value: 0, maxValue: 1),
      ));

      var (success, _) = await workerService.processInstantSync(processProgressChange,
        instantFiles: params.uploadFiles,
        downloadNewerThanDays: params.downloadNewerThanDays,
      );
      if (!success) {
        emit((state as InstantShareBaseState).copyWith(
          progressBlock: ProgressBlock(
              title: l10n.instantShareFailed, value: 0, maxValue: 1, status: .fail),
        ));
        await Future.delayed(const Duration(seconds: 2));
      } else {
        await Fluttertoast.showToast(
            msg: l10n.instantShareCompleted,
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            fontSize: 16.0
        );
      }

      await Future.delayed(const Duration(milliseconds: 500));
      await SystemNavigator.pop();
    });

    on<ShareStopEvent>((event, emit) async {
      await workerService.cancelInstantSync();
    });
  }
}
