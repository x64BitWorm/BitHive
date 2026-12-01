
import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:bit_hive/widgets/folder_pick_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../widgets/appbar_widget.dart';
import 'create_hive_bloc.dart';
import 'create_hive_event.dart';
import 'create_hive_state.dart';
import 'package:go_router/go_router.dart';

class CreateHiveScreen extends StatefulWidget {
  final void Function(String)? onCreate;

  const CreateHiveScreen({super.key, this.onCreate});

  @override
  State<StatefulWidget> createState() => _CreateHiveState();
}

class _CreateHiveState extends State<CreateHiveScreen> {
  final TextEditingController _folderController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _setupBlocListener();
  }

  void _setupBlocListener() {
    final createHiveBloc = context.read<CreateHiveBloc>();

    createHiveBloc.stream.listen((state) {
      if (state is CreateHiveInitialState && mounted) {
        _folderController.text = state.initialFolderPath;
      }

      if (state is CreateHiveProceedState && mounted) {
        context.go("/");
      }
    });
  }

  @override
  void dispose() {
    _folderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBarWidget(title: l10n.creatingHiveTitle),
      body: Padding(
        padding: .all(16.0),
        child: FractionallySizedBox(
          widthFactor: 0.75,
          child: Column(
            crossAxisAlignment: .start,
            mainAxisAlignment: .start,
            children: [
              Text(l10n.createHiveText),
              SizedBox(height: 30),
              FolderPickWidget(
                controller: _folderController,
                  labelText: l10n.contentFolder,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: .all(10.0),
        child: Row(
          mainAxisAlignment: .end,
          children: [
            FilledButton.icon(
              onPressed: () {
                final folderPath = _folderController.text.trim();
                context.read<CreateHiveBloc>().add(CreateHiveProceedEvent(path: folderPath));
              },
              icon: const Icon(Icons.arrow_forward),
              iconAlignment: .end,
              label: Text(l10n.createHive),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
