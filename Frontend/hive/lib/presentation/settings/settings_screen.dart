import 'package:bit_hive/l10n/app_localizations.dart';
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
            final l10n = AppLocalizations.of(context)!;
            if (state is SettingsLoadedState) {
              return Scaffold(
                appBar: AppBarWidget(title: l10n.settingsTitle),
                body: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      FolderInputWidget(
                        initialValue: state.contentPath,
                        label: l10n.contentPath,
                        hint: l10n.contentPathHint,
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
                          labelText: l10n.maxContentSizeGb,
                          helperText: l10n.maxContentSizeHint,
                          labelStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      FolderInputWidget(
                        initialValue: state.backupContentPath,
                        label: l10n.backupContentPath,
                        hint: l10n.backupContentPathHint,
                        onChanged: (v) {
                          _backupContentPath = v;
                        },
                      ),
                      Row(
                        mainAxisAlignment: .end,
                        children: [
                          Tooltip(
                            message: l10n.cleanTooltip,
                            child: TextButton(
                              onPressed: () async {
                                final confirmed = await showConfirmDialog(
                                  context,
                                  l10n.confirmation,
                                  l10n.cleanConfirmation,
                                );
                                if (confirmed == true) {
                                  context.read<SettingsBloc>().add(
                                    SettingsCleanHiveEvent(),
                                  );
                                }
                              },
                              child: Text(l10n.clean),
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red.shade900,
                            ),
                            onPressed: () =>
                                _showLeaveConfirmationDialog(context),
                            child: Text(l10n.resetHive),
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
                    tooltip: l10n.saveAndRestart,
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
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.confirmation),
          content: Text(l10n.resetHiveConfirmation),
          actions: <Widget>[
            TextButton(
              child: Text(l10n.cancel),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red.shade900),
              child: Text(l10n.confirm),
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
