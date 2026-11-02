import 'dart:io';

import 'package:bit_hive/services/bridge_service.dart';
import 'package:bit_hive/services/worker_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;

import '../../main.dart';
import '../../models/bridge_models.dart';
import '../../models/explore_files_models.dart';
import '../../utils/files.dart';
import 'explore_files_event.dart';
import 'explore_files_state.dart';

class ExploreFilesBloc extends Bloc<ExploreFilesEvent, ExploreFilesState> {
  final WorkerService workerService = getIt<WorkerService>();
  final BridgeService bridgeService = getIt<BridgeService>();
  ListTreeOut? lastTree;
  String? filterStr;

  ExploreFilesBloc() : super(ExploreFilesInitialState()) {
    on<ExploreFilesReloadEvent>((event, emit) async {
      ListTreeOut? tree = lastTree;

      if (!event.soft) {
        tree = await bridgeService.beeListTree(ListTreeIn(path: event.path));
        if (tree.error != null) {
          Fluttertoast.showToast(msg: "Unable to show tree - ${tree.error}");
          return;
        }

        tree.entries.sort((a, b) {
          if (a.isDir && !b.isDir) {
            return -1;
          }
          if (!a.isDir && b.isDir) {
            return 1;
          }

          return a.name.compareTo(b.name);
        });

        lastTree = tree;
      }

      if (tree == null) {
        return;
      }

      var existingFiles = (await listExistingFiles(tree.beePath))
          .map((path) => extractName(path)).toSet();

      emit(ExploreFilesBaseState(
        path: tree.path,
        beePath: tree.beePath,
        filter: filterStr,
        entries: tree.entries
            .where((entry) => filterStr == null || entry.name.toLowerCase().contains(filterStr!.toLowerCase()))
            .map((entry) => ListTreeEntryDto(
          name: entry.name,
          size: entry.size,
          isDir: entry.isDir,
          createdAt: entry.createdAt,
          exists: existingFiles.contains(entry.name),
        )).toList(),
      ));
    });

    on<ExploreFilesOpenFileEvent>((event, emit) async {
      if (event.exists == true) {
        await OpenFilex.open(p.join(event.beePath, extractName(event.path)));
      } else if (event.exists == false) {
        final s = state as ExploreFilesBaseState;
        final name = extractName(event.path);
        var entries = replaceExistenceByName(s.entries, name, null);
        emit(ExploreFilesBaseState(
          path: s.path,
          beePath: s.beePath,
          filter: filterStr,
          entries: entries,
        ));

        var error = await bridgeService.beeFlowSyncStart(SyncTreeIn(
            deadlineSeconds: 8 * 60 * 60,
            downloadFiles: [event.path],
        ));
        if (error != null) {
          Fluttertoast.showToast(msg: "Unable to download - $error");
          return;
        }

        error = await bridgeService.beeFlowSyncWait();
        if (error != null) {
          Fluttertoast.showToast(msg: "Unable to wait - $error");
          return;
        }

        entries = replaceExistenceByName(entries, name, true);
        emit(ExploreFilesBaseState(
          path: s.path,
          beePath: s.beePath,
          filter: filterStr,
          entries: entries,
        ));
      }
    });

    on<ExploreFilesFilterChangedEvent>((event, emit) async {
      filterStr = event.filter;
    });
  }

  Future<List<String>> listExistingFiles(String? path) async {
    if (path == null) {
      return [];
    }

    final dir = Directory(path);
    if (!await dir.exists()) {
      return [];
    }

    final result = <String>[];
    await for (final entity in dir.list(recursive: false)) {
      if (entity is File) {
        result.add(entity.path);
      }
    }

    return result;
  }

  List<ListTreeEntryDto> replaceExistenceByName(List<ListTreeEntryDto> entries, String name, bool? exists) {
    final ents = entries.toList();
    var idx = -1;
    ListTreeEntryDto? foundEnt;
    for (int i = 0; i < ents.length; i++) {
      if (ents[i].name == name) {
        idx = i;
        foundEnt = ents[i];
        break;
      }
    }

    if (foundEnt != null) {
      ents[idx] = ListTreeEntryDto(
          name: foundEnt.name,
          size: foundEnt.size,
          isDir: foundEnt.isDir,
          createdAt: foundEnt.createdAt,
          exists: exists,
      );
    }

    return ents;
  }
}
