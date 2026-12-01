import 'dart:async';

import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;

import '../../models/explore_files_models.dart';
import '../../utils/date.dart';
import '../../utils/files.dart';
import '../../widgets/appbar_widget.dart';
import '../../widgets/string_dialog.dart';
import 'explore_files_bloc.dart';
import 'explore_files_event.dart';
import 'explore_files_state.dart';

class ExploreFilesScreen extends StatefulWidget {
  const ExploreFilesScreen({super.key});

  @override
  State<ExploreFilesScreen> createState() => _ExploreFilesScreenState();
}

class _ExploreFilesScreenState extends State<ExploreFilesScreen> {
  final ScrollController _scrollController = ScrollController();
  Timer? _scrollPollTimer;

  final fileHeight = 64.0;

  @override
  void initState() {
    super.initState();
    context.read<ExploreFilesBloc>().add(ExploreFilesReloadEvent(path: "/"));

    _scrollPollTimer = Timer.periodic(
      const Duration(milliseconds: 500),
          (_) => _onScroll(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onScroll();
    });
  }

  @override
  void dispose() {
    _scrollPollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExploreFilesBloc, ExploreFilesState>(
      builder: (BuildContext context, ExploreFilesState state) {
        final l10n = AppLocalizations.of(context)!;
        final tree = state is ExploreFilesBaseState ? state : null;
        return Scaffold(
          appBar: AppBarWidget(caption: l10n.exploreTitle, actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (String value) async {
                if (value == 'filter' && tree != null) {
                  final filter = await showTextInputDialog(context, l10n.exploreFilterByName, tree.filter ?? "");
                  if (filter == null) {
                    return;
                  }
                  context.read<ExploreFilesBloc>().add(
                    ExploreFilesFilterChangedEvent(filter: filter),
                  );
                  context.read<ExploreFilesBloc>().add(
                    ExploreFilesReloadEvent(path: tree.path, soft: true),
                  );
                } else if (value == 'showLoaded' && tree != null) {
                  context.read<ExploreFilesBloc>().add(
                    ExploreFilesShowLoadedChanged(),
                  );
                  context.read<ExploreFilesBloc>().add(
                    ExploreFilesReloadEvent(path: tree.path, soft: true),
                  );
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'filter',
                  child: Row(
                    children: [
                      const Icon(Icons.find_in_page),
                      const SizedBox(width: 12),
                      Text(l10n.exploreFilter),
                    ],
                  ),
                ),
                CheckedPopupMenuItem<String>(
                  value: 'showLoaded',
                  checked: tree?.showLoaded ?? false,
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Text(l10n.exploreShowLoaded),
                    ],
                  ),
                ),
              ],
            ),
          ]),
          body: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: tree != null
                  ? [
                      Text(
                        l10n.exploreEntries(tree.path, tree.entries.length),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (tree.path != "/")
                        ListTile(
                          leading: Icon(Icons.keyboard_return),
                          title: Text(
                            l10n.exploreBack,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          onTap: () {
                            var upper = p.dirname(tree.path);
                            if (!upper.endsWith("/")) {
                              upper += "/";
                            }
                            context.read<ExploreFilesBloc>().add(
                              ExploreFilesReloadEvent(path: upper),
                            );
                          },
                        ),
                      Expanded(
                        child: Scrollbar(
                          controller: _scrollController,
                          interactive: true,
                          child: ListView.builder(
                            controller: _scrollController,
                            itemExtent: fileHeight,
                            itemCount: tree.entries.length,
                            itemBuilder: (context, index) => entryElement(tree, tree.entries[index]),
                          ),
                        ),
                      ),
                    ]
                  : [CircularProgressIndicator()],
            ),
          ),
        );
      },
    );
  }

  void _onScroll() {
    if (!mounted) return;
    if (!_scrollController.hasClients) return;

    final tree = context.read<ExploreFilesBloc>().state;
    if (tree is! ExploreFilesBaseState || tree.entries.isEmpty) return;

    final pos = _scrollController.position;
    final offset = pos.pixels;
    final viewport = pos.viewportDimension;
    final total = tree.entries.length;

    final first = (offset / fileHeight).floor().clamp(0, total - 1);
    final last  = ((offset + viewport) / fileHeight).ceil().clamp(0, total - 1);

    final prefetchFirst = (first - 1).clamp(0, total - 1);
    final prefetchLast  = (last  + 1).clamp(0, total - 1);

    final visible = <String>{
      for (var i = prefetchFirst; i <= prefetchLast; i++)
        tree.entries[i].name,
    };

    context.read<ExploreFilesBloc>().add(ExploreFilesVisibleChanged(visible: visible));
  }

  Widget entryElement(ExploreFilesBaseState tree, ListTreeEntryDto entry) {
    final status = entry.isDir
        ? ""
        : entry.exists == null
        ? "⟳"
        : entry.exists == true || !tree.showLoaded
        ? " "
        : "⤓";
    return ListTile(
      key: ValueKey<String>(entry.name),
      leading: SizedBox(
        width: 64,
        height: fileHeight,
        child: entry.isDir
            ? Icon(Icons.folder)
            : entry.image == null
            ? Icon(Icons.insert_drive_file)
            : Image.memory(entry.image!, fit: BoxFit.cover),
      ),
      title: Text(entry.name, maxLines: 1, overflow: .ellipsis, style: Theme.of(context).textTheme.bodyMedium),
      subtitle: Text(
        "$status ${bytesToHumanReadableSize(entry.size)}, ${formatDate(entry.createdAt)}",
        style: Theme.of(context).textTheme.bodySmall,
      ),
      onTap: () {
        if (entry.isDir) {
          context.read<ExploreFilesBloc>().add(
            ExploreFilesReloadEvent(path: "${tree.path}${entry.name}/"),
          );
          return;
        }

        if (tree.beePath != null) {
          context.read<ExploreFilesBloc>().add(
            ExploreFilesOpenFileEvent(
              path: "${tree.path}${entry.name}",
              beePath: tree.beePath!,
            ),
          );
        }
      },
    );
  }
}
