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

  @override
  void initState() {
    super.initState();
    context.read<ExploreFilesBloc>().add(ExploreFilesReloadEvent(path: "/"));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExploreFilesBloc, ExploreFilesState>(
      builder: (BuildContext context, ExploreFilesState state) {
        final tree = state is ExploreFilesBaseState ? state : null;
        return Scaffold(
          appBar: AppBarWidget(caption: 'Explore', actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (String value) async {
                if (value == 'filter' && tree != null) {
                  final filter = await showTextInputDialog(context, "Filter by name", tree.filter ?? "");
                  if (filter == null) {
                    return;
                  }
                  context.read<ExploreFilesBloc>().add(
                    ExploreFilesFilterChangedEvent(filter: filter),
                  );
                  context.read<ExploreFilesBloc>().add(
                    ExploreFilesReloadEvent(path: tree.path, soft: true),
                  );
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'filter',
                  child: Row(
                    children: [
                      Icon(Icons.find_in_page),
                      SizedBox(width: 12),
                      Text('Filter'),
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
                        "${tree.path} (${tree.entries.length} entries)",
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (tree.path != "/")
                        ListTile(
                          leading: Icon(Icons.keyboard_return),
                          title: Text(
                            "Back",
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
                            itemExtent: 64.0,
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

  Widget entryElement(ExploreFilesBaseState tree, ListTreeEntryDto entry) {
    final status = entry.isDir
        ? ""
        : entry.exists == null
        ? "⟳"
        : entry.exists == true
        ? " "
        : "⤓";
    return ListTile(
      key: ValueKey<String>(entry.name),
      leading: Icon(entry.isDir ? Icons.folder : Icons.insert_drive_file),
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
              exists: entry.exists,
            ),
          );
        }
      },
    );
  }
}
