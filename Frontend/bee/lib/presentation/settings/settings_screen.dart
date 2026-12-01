import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:bit_hive/presentation/settings/settings_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/appbar_widget.dart';
import 'settings_bloc.dart';
import 'settings_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

@Preview(name: 'Settings Screen', size: Size(300, 600))
Widget settingsScreenPreview() {
  return BlocProvider<SettingsBloc>(
    create: (_) => SettingsBloc(),
    child: const SettingsScreen(),
  );
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(SettingsOpenedEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (BuildContext context, SettingsState state) {
        var backgroundSync = state.backgroundSync;
        var reminderNotifications = state.reminderNotifications;
        final l10n = AppLocalizations.of(context)!;

        return Scaffold(
          appBar: AppBarWidget(caption: l10n.settingsTitle),
          body: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SwitchListTile(
                  title: Text(
                    l10n.settingsBackgroundSync,
                    style: const TextStyle(fontSize: 18.0),
                  ),
                  value: backgroundSync,
                  onChanged: (bool value) =>
                    context.read<SettingsBloc>().add(SettingsBackgroundSyncChangedEvent(enabled: value)),
                ),
                SwitchListTile(
                  title: Text(
                    l10n.settingsReminderNotifications,
                    style: const TextStyle(fontSize: 18.0),
                  ),
                  value: reminderNotifications,
                  onChanged: (bool value) =>
                      context.read<SettingsBloc>().add(SettingsReminderNotificationsChangedEvent(enabled: value)),
                ),
                ListTile(
                  trailing: state.usesEncryption
                    ? const Icon(Icons.lock_outlined)
                    : const Icon(Icons.lock_open_outlined),
                  title: Text(
                    l10n.settingsEncryption,
                    style: const TextStyle(fontSize: 18.0),
                  ),
                  onTap: () => context.push("/encryption"),
                ),
                Spacer(),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red.shade900,
                    ),
                    onPressed: () => _showLeaveConfirmationDialog(context),
                    child: Text(l10n.settingsLeaveHive),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLeaveConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;
        return AlertDialog(
          title: Text(l10n.settingsLeaveHiveTitle),
          content: Text(
            l10n.settingsLeaveHiveMessage,
          ),
          actions: <Widget>[
            TextButton(
              child: Text(l10n.cancel),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.red.shade900,
              ),
              child: Text(l10n.confirm),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<SettingsBloc>().add(SettingsLeaveHiveEvent());
              },
            ),
          ],
        );
      },
    );
  }
}
