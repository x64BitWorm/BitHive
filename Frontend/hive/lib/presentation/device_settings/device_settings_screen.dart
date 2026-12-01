import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:bit_hive/models/device_settings.dart';
import 'package:bit_hive/widgets/locations_widget.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../widgets/appbar_widget.dart';
import 'device_settings_bloc.dart';
import 'device_settings_event.dart';
import 'device_settings_presentation_event.dart';
import 'device_settings_state.dart';

class DeviceSettingsScreen extends StatelessWidget {
  final int deviceId;

  const DeviceSettingsScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DeviceSettingsBloc>(
      create: (_) =>
          DeviceSettingsBloc()
            ..add(DeviceSettingsInitEvent(deviceId: deviceId)),
      child: _DeviceSettingsBody(),
    );
  }
}

class _DeviceSettingsBody extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _DeviceSettingsBodyState();
}

class _DeviceSettingsBodyState extends State<_DeviceSettingsBody> {
  final TextEditingController periodController = TextEditingController();
  List<FolderBinding> _selectedFolders = [];
  String _deviceName = "";
  int _permissions = 0;

  @override
  void dispose() {
    periodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<
      DeviceSettingsBloc,
      DeviceSettingsPresentationEvent
    >(
      listener: (context, event) {
        if (event is DeviceSettingsToastPresentationEvent) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(event.message)));
        }
      },
      child: BlocConsumer<DeviceSettingsBloc, DeviceSettingsState>(
        listener: (context, state) {
          if (state is DeviceSettingsDisplayState) {
            setState(() {
              _selectedFolders = state.settings.locations;
              _deviceName = state.deviceInfo.name;
              _permissions = state.deviceInfo.permissions;
            });
          } else if (state is DeviceSettingsSavedState ||
              state is DeviceSettingsKickedState) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final l10n = AppLocalizations.of(context)!;
          if (state is DeviceSettingsLoadingState) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is! DeviceSettingsDisplayState) {
            return Scaffold(
              body: Center(child: Text(l10n.deviceNotFound)),
            );
          }

          final settings = state.settings;
          final deviceInfo = state.deviceInfo;

          return Scaffold(
            appBar: AppBarWidget(
              title: l10n.deviceSettingsTitle,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  color: Colors.white,
                  tooltip: l10n.close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: Theme.of(context).textTheme.bodyMedium,
                        children: [
                          TextSpan(text: l10n.addedPrefix),
                          TextSpan(
                            text: deviceInfo.firstConnect,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(text: l10n.lastSyncPrefix),
                          TextSpan(
                            text: deviceInfo.lastConnect,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.locationsTitle,
                                    style: TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  Expanded(
                                    child: LocationsWidget(
                                      basicItems: settings.basicItems,
                                      initialSelected: _selectedFolders,
                                      onSelectionChanged: (selectedFolders) {
                                        setState(() {
                                          _selectedFolders = selectedFolders;
                                        });
                                      },
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.bottomRight,
                                    child: Tooltip(
                                      message: l10n.changeBackupFolderTooltip,
                                      child: TextButton(
                                        onPressed: () => context
                                            .read<DeviceSettingsBloc>()
                                            .add(
                                          DeviceSettingsChangeHiveFolderEvent(),
                                        ),
                                        style: TextButton.styleFrom(),
                                        child: Text(
                                          l10n.changeBackupFolder(settings.rootFolder),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.generalTitle,
                                    style: TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Column(
                                      spacing: 10.0,
                                      children: [
                                        TextFormField(
                                          initialValue: _deviceName,
                                          decoration: InputDecoration(
                                            labelText: l10n.deviceNameLabel,
                                            labelStyle: Theme.of(context,).textTheme.bodyMedium,
                                          ),
                                          style: Theme.of(context,).textTheme.bodyMedium,
                                          onChanged: (value) => {
                                            setState(() {
                                              _deviceName = value;
                                            }),
                                          },
                                        ),
                                        DropdownMenu<int>(
                                          textStyle: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium,
                                          requestFocusOnTap: false,
                                          enableSearch: false,
                                          controller: periodController,
                                          initialSelection: settings.backupPeriod,
                                          label: Text(l10n.backupPeriod),
                                          onSelected: (int? value) {
                                            if (value != null) {
                                              settings.backupPeriod = value;
                                            }
                                          },
                                          inputDecorationTheme:
                                          InputDecorationTheme(
                                            labelStyle: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                          ),
                                          dropdownMenuEntries: [
                                            DropdownMenuEntry(
                                              value: 86400000000000,
                                              label: l10n.period1Day,
                                            ),
                                            DropdownMenuEntry(
                                              value: 259200000000000,
                                              label: l10n.period3Days,
                                            ),
                                            DropdownMenuEntry(
                                              value: 604800000000000,
                                              label: l10n.period1Week,
                                            ),
                                            DropdownMenuEntry(
                                              value: 1209600000000000,
                                              label: l10n.period2Weeks,
                                            ),
                                            DropdownMenuEntry(
                                              value: 2592000000000000,
                                              label: l10n.period1Month,
                                            ),
                                          ],
                                          expandedInsets: EdgeInsets.zero,
                                        ),
                                        CheckboxListTile(
                                          value: (_permissions & 1) != 0,
                                          onChanged: (bool? value) {
                                            setState(() {
                                              _permissions = _permissions & ~1 | (value == true ? 1 : 0);
                                            });
                                          },
                                          title: Tooltip(
                                            message: l10n.fullContentAccessTooltip,
                                            child: Text(
                                              l10n.fullContentAccess,
                                              style: Theme.of(context,).textTheme.bodyMedium,
                                            ),
                                          ),
                                        ),
                                        CheckboxListTile(
                                          value: (_permissions & 2) != 0,
                                          onChanged: (bool? value) {
                                            setState(() {
                                              _permissions = _permissions & ~2 | (value == true ? 2 : 0);
                                            });
                                          },
                                          title: Tooltip(
                                            message: l10n.backupContentTooltip,
                                            child: Text(
                                              l10n.backupContent,
                                              style: Theme.of(context,).textTheme.bodyMedium,
                                            ),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.bottomRight,
                                          child: TextButton(
                                            onPressed: () =>
                                                _showKickConfirmationDialog(
                                                  context,
                                                  deviceInfo.name,
                                                ),
                                            style: TextButton.styleFrom(
                                              foregroundColor: Colors.red,
                                            ),
                                            child: Text(l10n.kickDevice),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            floatingActionButton: SizedBox(
              width: 60,
              height: 60,
              child: FloatingActionButton(
                onPressed: () {
                  settings.locations = _selectedFolders;
                  context.read<DeviceSettingsBloc>().add(
                    DeviceSettingsSaveEvent(
                      locations: _selectedFolders,
                      backupPeriod: settings.backupPeriod,
                      name: _deviceName,
                      permissions: _permissions,
                    ),
                  );
                },
                tooltip: l10n.save,
                child: const Icon(Icons.done, size: 40),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showKickConfirmationDialog(BuildContext ctx, String deviceLabel) {
    showDialog(
      context: ctx,
      builder: (BuildContext context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.kickDevice),
          content: Text(l10n.kickDeviceConfirmation(deviceLabel)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                ctx.read<DeviceSettingsBloc>().add(
                  DeviceSettingsKickEvent(),
                );
              },
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: Text(l10n.kick),
            ),
          ],
        );
      },
    );
  }
}
