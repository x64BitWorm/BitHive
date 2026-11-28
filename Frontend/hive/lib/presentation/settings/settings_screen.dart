import 'package:bit_hive/presentation/settings/settings_event.dart';
import 'package:bit_hive/presentation/settings/settings_presentation_event.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/appbar_widget.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/folder_input_widget/folder_input_widget.dart';
import 'settings_bloc.dart';
import 'settings_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _controllerSizeGb;
  String _contentPath = "";
  String _backupContentPath = "";

  @override
  void initState() {
    super.initState();
    _controllerSizeGb = TextEditingController();
    context.read<SettingsBloc>().add(SettingsInitEvent());
  }

  @override
  void dispose() {
    _controllerSizeGb.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<SettingsBloc, SettingsPresentationEvent>(
      listener: (context, event) {
        if (event is SettingsToastPresentationEvent) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(event.message)));
        }
      },
      child: BlocListener<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsLoadedState) {
            if (_contentPath != state.contentPath) {
              _contentPath = state.contentPath;
            }
            if (_backupContentPath != state.backupContentPath) {
              _backupContentPath = state.backupContentPath;
            }
            _controllerSizeGb.text = state.maxSizeGb?.toString() ?? '';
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
                      TextField(
                        controller: _controllerSizeGb,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^(?:[1-9][0-9]*)?$'),
                          ),
                        ],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Max content size (GB)',
                          helperText:
                              'Leave blank if you do not need to limit size',
                          labelStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      FolderInputWidget(
                        initialValue: state.backupContentPath,
                        label: 'Backup content path',
                        hint: 'Second copy of content path (optional)',
                        onChanged: (v) {
                          _backupContentPath = v;
                        },
                      ),
                      Row(
                        mainAxisAlignment: .end,
                        children: [
                          Tooltip(
                            message:
                                'Delete "InProgress" files (.btat). Necessary after encryption keys changes on Bees',
                            child: TextButton(
                              onPressed: () async {
                                final confirmed = await showConfirmDialog(
                                  context,
                                  "Confirmation",
                                  "All .btat files will be removed. This will not affect downloaded data. Continue?",
                                );
                                if (confirmed == true) {
                                  context.read<SettingsBloc>().add(
                                    SettingsCleanHiveEvent(),
                                  );
                                }
                              },
                              child: const Text('Clean'),
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red.shade900,
                            ),
                            onPressed: () =>
                                _showLeaveConfirmationDialog(context),
                            child: Text('Reset Hive'),
                          ),
                        ],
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
                      final newBackupPath = _backupContentPath;
                      final maxSizeGb = int.tryParse(_controllerSizeGb.text);
                      context.read<SettingsBloc>().add(
                        SettingsSaveAndRestartEvent(
                          contentPath: newPath,
                          backupContentPath: newBackupPath,
                          maxSizeGb: maxSizeGb,
                        ),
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
      ),
    );
  }

  void _showLeaveConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirmation'),
          content: const Text(
            'Do you want to reset Hive? All devices and settings will be deleted and the app will return to its initial state. Hive content data will NOT be deleted.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red.shade900),
              child: const Text('Confirm'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<SettingsBloc>().add(SettingsResetHiveEvent());
              },
            ),
          ],
        );
      },
    );
  }
}
