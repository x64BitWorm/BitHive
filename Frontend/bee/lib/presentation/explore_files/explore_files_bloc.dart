import 'dart:io';
import 'package:bit_hive/services/bridge_service.dart';
import 'package:bit_hive/services/log_service.dart';
import 'package:bit_hive/services/worker_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'dart:typed_data';

import '../../main.dart';
import '../../models/bridge_models.dart';
import '../../models/explore_files_models.dart';
import '../../utils/files.dart';
import 'explore_files_event.dart';
import 'explore_files_state.dart';

class ExploreFilesBloc extends Bloc<ExploreFilesEvent, ExploreFilesState> {
  final WorkerService workerService = getIt<WorkerService>();
  final BridgeService bridgeService = getIt<BridgeService>();
  final LogService logService = getIt<LogService>();

  ListTreeOut? lastTree;
  String? filterStr;
  bool showLoaded = false;
  Map<String, Uint8List> images = <String, Uint8List>{};
  Set<String> requestedImages = <String>{};

  ExploreFilesBloc() : super(ExploreFilesInitialState()) {
    on<ExploreFilesReloadEvent>((event, emit) async {
      ListTreeOut? tree = lastTree;

      if (!event.soft) {
        images.clear();
        requestedImages.clear();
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

      Set<String> existingFiles = <String>{};
      if (showLoaded) {
        existingFiles = (await listExistingFiles(tree.beePath))
            .map((path) => extractName(path)).toSet();
      }

      emit(ExploreFilesBaseState(
        path: tree.path,
        beePath: tree.beePath,
        filter: filterStr,
        showLoaded: showLoaded,
        entries: tree.entries
            .where((entry) => filterStr == null || entry.name.toLowerCase().contains(filterStr!.toLowerCase()))
            .map((entry) => ListTreeEntryDto(
          name: entry.name,
          size: entry.size,
          isDir: entry.isDir,
          createdAt: entry.createdAt,
          exists: existingFiles.contains(entry.name),
          image: images[entry.name],
        )).toList(),
      ));
    });

    on<ExploreFilesOpenFileEvent>((event, emit) async {
      final path = p.join(event.beePath, extractName(event.path));
      final exists = await fileExists(path);
      logService.log("[Explore] Open '$path': exists=$exists");
      if (exists) {
        try {
          final result = await OpenFilex.open(path);
          logService.log("[Explore] Open result: ${result.type} '${result.message}'");
        } catch (e) {
          logService.log("[Explore] Open failed '$e'");
        }
      } else {
        final s = state as ExploreFilesBaseState;
        final name = extractName(event.path);
        var entries = replaceExistenceByName(s.entries, name, null);
        emit(ExploreFilesBaseState(
          path: s.path,
          beePath: s.beePath,
          filter: filterStr,
          showLoaded: showLoaded,
          entries: entries,
        ));

        var error = await bridgeService.beeFlowSyncStart(SyncTreeIn(
            deadlineSeconds: 8 * 60 * 60,
            downloadFiles: [event.path],
        ));
        if (error != null) {
          logService.log("[Explore] Cannot start download of '$path': $error");
          Fluttertoast.showToast(msg: "Unable to download - $error");
          return;
        }

        error = await bridgeService.beeFlowSyncWait();
        if (error != null) {
          logService.log("[Explore] Download of '$path' failed: $error");
          Fluttertoast.showToast(msg: "Unable to wait - $error");
          return;
        }
        logService.log("[Explore] Downloaded '$path', exists=${await fileExists(path)}");

        entries = replaceExistenceByName(entries, name, true);
        emit(ExploreFilesBaseState(
          path: s.path,
          beePath: s.beePath,
          filter: filterStr,
          showLoaded: showLoaded,
          entries: entries,
        ));
      }
    });

    on<ExploreFilesFilterChangedEvent>((event, emit) async {
      filterStr = event.filter;
    });

    on<ExploreFilesShowLoadedChanged>((event, emit) async {
      showLoaded = !showLoaded;
    });

    on<ExploreFilesVisibleChanged>((event, emit) async {
      final s = state as ExploreFilesBaseState;

      final imagesRequested = event.visible.where((v) => !images.containsKey(v) && !requestedImages.contains(v)).take(5);
      if (imagesRequested.isEmpty) {
        return;
      }

      final result = await bridgeService.beeGetThumbnails(GetThumbnailsIn(
        path: s.path,
        files: imagesRequested.toList(),
      ));
      for (final k in result.thumbnails.keys) {
        images[k] = result.thumbnails[k]!;
      }
      requestedImages.addAll(imagesRequested);

      final entries = s.entries.toList();
      for(int i = 0; i < entries.length; i++) {
        final ent = entries[i];
        entries[i] = ListTreeEntryDto(
          name: ent.name,
          size: ent.size,
          isDir: ent.isDir,
          createdAt: ent.createdAt,
          exists: ent.exists,
          image: images[ent.name],
        );
      }

      emit(ExploreFilesBaseState(
        path: s.path,
        beePath: s.beePath,
        filter: filterStr,
        showLoaded: showLoaded,
        entries: entries,
      ));
    });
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
          image: images[foundEnt.name],
      );
    }

    return ents;
  }
}
