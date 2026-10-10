import 'package:bit_hive/presentation/settings/settings_event.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/appbar_widget.dart';
import '../../widgets/folder_input_widget/folder_input_widget.dart';
import 'settings_bloc.dart';
import 'settings_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _contentPath = "";

  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(SettingsInitEvent());
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listener: (context, state) {
        if (state is SettingsLoadedState) {
          if (_contentPath != state.contentPath) {
            _contentPath = state.contentPath;
          }
        }
      },
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (BuildContext context, SettingsState state) {
          if (state is SettingsLoadedState) {
            return Scaffold(
              appBar: AppBarWidget(title: 'Settings'),
              body: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    FolderInputWidget(
                      initialValue: state.contentPath,
                      label: 'Content Path',
                      hint: 'Move content manually, if path changed',
                      onChanged: (v) {
                        _contentPath = v;
                      },
                    ),
                  ],
                ),
              ),
              floatingActionButton: SizedBox(
                width: 60,
                height: 60,
                child: FloatingActionButton(
                  onPressed: () {
                    final newPath = _contentPath;
                    context.read<SettingsBloc>().add(
                      SettingsSaveAndRestartEvent(contentPath: newPath),
                    );
                  },
                  tooltip: 'Save & Restart',
                  child: const Icon(Icons.save, size: 40),
                ),
              ),
            );
          }

          return CircularProgressIndicator(
            color: Colors.blue,
            backgroundColor: Colors.grey[200],
            strokeWidth: 4.0,
          );
        },
      ),
    );
  }
}
